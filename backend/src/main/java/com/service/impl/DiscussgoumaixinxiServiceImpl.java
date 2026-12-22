package com.service.impl;

import org.springframework.stereotype.Service;
import java.util.Map;
import java.util.List;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.utils.PageUtils;
import com.utils.Query;


import com.dao.DiscussgoumaixinxiDao;
import com.entity.DiscussgoumaixinxiEntity;
import com.service.DiscussgoumaixinxiService;
import com.entity.vo.DiscussgoumaixinxiVO;
import com.entity.view.DiscussgoumaixinxiView;

@Service("discussgoumaixinxiService")
public class DiscussgoumaixinxiServiceImpl extends ServiceImpl<DiscussgoumaixinxiDao, DiscussgoumaixinxiEntity> implements DiscussgoumaixinxiService {
	
	
    @Override
    public PageUtils queryPage(Map<String, Object> params) {
        Page<DiscussgoumaixinxiEntity> page = this.page(
                new Query<DiscussgoumaixinxiEntity>(params).getPage(),
                new QueryWrapper<DiscussgoumaixinxiEntity>()
        );
        return new PageUtils(page);
    }
    
    @Override
	public PageUtils queryPage(Map<String, Object> params, Wrapper<DiscussgoumaixinxiEntity> wrapper) {
		  Page<DiscussgoumaixinxiView> page =new Query<DiscussgoumaixinxiView>(params).getPage();
	        page.setRecords(baseMapper.selectListView(page,wrapper));
	    	PageUtils pageUtil = new PageUtils(page);
	    	return pageUtil;
 	}

    
    @Override
	public List<DiscussgoumaixinxiVO> selectListVO(Wrapper<DiscussgoumaixinxiEntity> wrapper) {
 		return baseMapper.selectListVO(wrapper);
	}
	
	@Override
	public DiscussgoumaixinxiVO selectVO(Wrapper<DiscussgoumaixinxiEntity> wrapper) {
 		return baseMapper.selectVO(wrapper);
	}
	
	@Override
	public List<DiscussgoumaixinxiView> selectListView(Wrapper<DiscussgoumaixinxiEntity> wrapper) {
		return baseMapper.selectListView(wrapper);
	}

	@Override
	public DiscussgoumaixinxiView selectView(Wrapper<DiscussgoumaixinxiEntity> wrapper) {
		return baseMapper.selectView(wrapper);
	}


}

