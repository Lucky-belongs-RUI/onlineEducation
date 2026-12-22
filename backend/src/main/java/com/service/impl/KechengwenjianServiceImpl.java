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


import com.dao.KechengwenjianDao;
import com.entity.KechengwenjianEntity;
import com.service.KechengwenjianService;
import com.entity.vo.KechengwenjianVO;
import com.entity.view.KechengwenjianView;

@Service("kechengwenjianService")
public class KechengwenjianServiceImpl extends ServiceImpl<KechengwenjianDao, KechengwenjianEntity> implements KechengwenjianService {
	
	
    @Override
    public PageUtils queryPage(Map<String, Object> params) {
        Page<KechengwenjianEntity> page = this.page(
                new Query<KechengwenjianEntity>(params).getPage(),
                new QueryWrapper<KechengwenjianEntity>()
        );
        return new PageUtils(page);
    }
    
    @Override
	public PageUtils queryPage(Map<String, Object> params, Wrapper<KechengwenjianEntity> wrapper) {
		  Page<KechengwenjianView> page =new Query<KechengwenjianView>(params).getPage();
	        page.setRecords(baseMapper.selectListView(page,wrapper));
	    	PageUtils pageUtil = new PageUtils(page);
	    	return pageUtil;
 	}

    
    @Override
	public List<KechengwenjianVO> selectListVO(Wrapper<KechengwenjianEntity> wrapper) {
 		return baseMapper.selectListVO(wrapper);
	}
	
	@Override
	public KechengwenjianVO selectVO(Wrapper<KechengwenjianEntity> wrapper) {
 		return baseMapper.selectVO(wrapper);
	}
	
	@Override
	public List<KechengwenjianView> selectListView(Wrapper<KechengwenjianEntity> wrapper) {
		return baseMapper.selectListView(wrapper);
	}

	@Override
	public KechengwenjianView selectView(Wrapper<KechengwenjianEntity> wrapper) {
		return baseMapper.selectView(wrapper);
	}


}

