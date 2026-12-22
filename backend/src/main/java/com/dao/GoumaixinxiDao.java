package com.dao;

import com.entity.GoumaixinxiEntity;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import java.util.List;
import java.util.Map;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;

import org.apache.ibatis.annotations.Param;
import com.entity.vo.GoumaixinxiVO;
import com.entity.view.GoumaixinxiView;


/**
 * 购买信息
 * 
 * @author 
 * @email 
 * @date 2024-04-07 10:38:53
 */
public interface GoumaixinxiDao extends BaseMapper<GoumaixinxiEntity> {
	
	List<GoumaixinxiVO> selectListVO(@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);
	
	GoumaixinxiVO selectVO(@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);
	
	List<GoumaixinxiView> selectListView(@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);

	List<GoumaixinxiView> selectListView(IPage<?> page,@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);

	
	GoumaixinxiView selectView(@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);
	

}

