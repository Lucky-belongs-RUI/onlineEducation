package com.dao;

import com.entity.KechengxinxiEntity;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import java.util.List;
import java.util.Map;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;

import org.apache.ibatis.annotations.Param;
import com.entity.vo.KechengxinxiVO;
import com.entity.view.KechengxinxiView;


/**
 * 课程信息
 * 
 * @author 
 * @email 
 * @date 2024-04-07 10:38:53
 */
public interface KechengxinxiDao extends BaseMapper<KechengxinxiEntity> {
	
	List<KechengxinxiVO> selectListVO(@Param("ew") Wrapper<KechengxinxiEntity> wrapper);
	
	KechengxinxiVO selectVO(@Param("ew") Wrapper<KechengxinxiEntity> wrapper);
	
	List<KechengxinxiView> selectListView(@Param("ew") Wrapper<KechengxinxiEntity> wrapper);

	List<KechengxinxiView> selectListView(IPage<?> page,@Param("ew") Wrapper<KechengxinxiEntity> wrapper);

	
	KechengxinxiView selectView(@Param("ew") Wrapper<KechengxinxiEntity> wrapper);
	

}

