package com.dao;

import com.entity.DiscussgoumaixinxiEntity;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import java.util.List;
import java.util.Map;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;

import org.apache.ibatis.annotations.Param;
import com.entity.vo.DiscussgoumaixinxiVO;
import com.entity.view.DiscussgoumaixinxiView;


/**
 * 购买信息评论表
 * 
 * @author 
 * @email 
 * @date 2024-04-07 10:38:55
 */
public interface DiscussgoumaixinxiDao extends BaseMapper<DiscussgoumaixinxiEntity> {
	
	List<DiscussgoumaixinxiVO> selectListVO(@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);
	
	DiscussgoumaixinxiVO selectVO(@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);
	
	List<DiscussgoumaixinxiView> selectListView(@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);

	List<DiscussgoumaixinxiView> selectListView(IPage<?> page,@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);

	
	DiscussgoumaixinxiView selectView(@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);
	

}

