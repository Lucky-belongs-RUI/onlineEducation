package com.service.impl;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;
import java.util.Map;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.utils.PageUtils;
import com.utils.Query;


import com.dao.GoumaixinxiDao;
import com.entity.GoumaixinxiEntity;
import com.service.GoumaixinxiService;
import com.service.XianxiakechengService;
import com.entity.vo.GoumaixinxiVO;
import com.entity.view.GoumaixinxiView;

@Service("goumaixinxiService")
public class GoumaixinxiServiceImpl extends ServiceImpl<GoumaixinxiDao, GoumaixinxiEntity> implements GoumaixinxiService {

    /** 线下课程来源表名 */
    private static final String TABLE_XIANXIA = "xianxiakecheng";

    @Autowired
    private XianxiakechengService xianxiakechengService;
	
	
    @Override
    public PageUtils queryPage(Map<String, Object> params) {
        Page<GoumaixinxiEntity> page = this.page(
                new Query<GoumaixinxiEntity>(params).getPage(),
                new QueryWrapper<GoumaixinxiEntity>()
        );
        return new PageUtils(page);
    }
    
    @Override
	public PageUtils queryPage(Map<String, Object> params, Wrapper<GoumaixinxiEntity> wrapper) {
		  Page<GoumaixinxiView> page =new Query<GoumaixinxiView>(params).getPage();
	        page.setRecords(baseMapper.selectListView(page,wrapper));
	    	PageUtils pageUtil = new PageUtils(page);
	    	return pageUtil;
 	}

    
    @Override
	public List<GoumaixinxiVO> selectListVO(Wrapper<GoumaixinxiEntity> wrapper) {
 		return baseMapper.selectListVO(wrapper);
	}
	
	@Override
	public GoumaixinxiVO selectVO(Wrapper<GoumaixinxiEntity> wrapper) {
 		return baseMapper.selectVO(wrapper);
	}
	
	@Override
	public List<GoumaixinxiView> selectListView(Wrapper<GoumaixinxiEntity> wrapper) {
		return baseMapper.selectListView(wrapper);
	}

	@Override
	public GoumaixinxiView selectView(Wrapper<GoumaixinxiEntity> wrapper) {
		return baseMapper.selectView(wrapper);
	}

	@Override
	@Transactional
	public int cancelOrder(Long id, Long userid) {
		if (id == null) {
			return 0;
		}
		GoumaixinxiEntity order = this.getById(id);
		if (order == null) {
			return 0;
		}
		if (userid != null && order.getCrossuserid() != null && !userid.equals(order.getCrossuserid())) {
			return -2;
		}
		if ("已支付".equals(order.getIspay())) {
			return -1;
		}
		if (STATUS_CANCELED.equals(order.getIspay())) {
			return -3;
		}
		// 条件更新：只有仍是「未支付」时才能置为已取消，避免并发下重复归还名额
		UpdateWrapper<GoumaixinxiEntity> uw = new UpdateWrapper<>();
		uw.eq("id", id).eq("ispay", "未支付").set("ispay", STATUS_CANCELED);
		if (!this.update(uw)) {
			GoumaixinxiEntity latest = this.getById(id);
			if (latest == null) {
				return 0;
			}
			return "已支付".equals(latest.getIspay()) ? -1 : -3;
		}
		if (TABLE_XIANXIA.equals(order.getCrosstable()) && order.getCrossrefid() != null) {
			xianxiakechengService.restoreStock(order.getCrossrefid());
		}
		return 1;
	}

	@Override
	@Transactional
	public int autoCancelExpired() {
		Date deadline = new Date(System.currentTimeMillis() - PAY_TIMEOUT_MINUTES * 60L * 1000L);
		List<GoumaixinxiEntity> expired = this.list(new QueryWrapper<GoumaixinxiEntity>()
				.eq("crosstable", TABLE_XIANXIA)
				.eq("ispay", "未支付")
				.lt("addtime", deadline));
		int count = 0;
		for (GoumaixinxiEntity order : expired) {
			UpdateWrapper<GoumaixinxiEntity> uw = new UpdateWrapper<>();
			uw.eq("id", order.getId()).eq("ispay", "未支付").set("ispay", STATUS_CANCELED);
			if (!this.update(uw)) {
				continue;
			}
			if (order.getCrossrefid() != null) {
				xianxiakechengService.restoreStock(order.getCrossrefid());
			}
			count++;
		}
		return count;
	}

}

