package com.dao;

import com.entity.KechengwenjianEntity;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import java.util.List;
import java.util.Map;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;

import org.apache.ibatis.annotations.Param;
import com.entity.vo.KechengwenjianVO;
import com.entity.view.KechengwenjianView;


/**
 * 课程文件
 * 
 * @author 
 * @email 
 * @date 2024-04-07 10:38:54
 */
public interface KechengwenjianDao extends BaseMapper<KechengwenjianEntity> {
	
	List<KechengwenjianVO> selectListVO(@Param("ew") Wrapper<KechengwenjianEntity> wrapper);
	
	KechengwenjianVO selectVO(@Param("ew") Wrapper<KechengwenjianEntity> wrapper);
	
	List<KechengwenjianView> selectListView(@Param("ew") Wrapper<KechengwenjianEntity> wrapper);

	List<KechengwenjianView> selectListView(IPage<?> page,@Param("ew") Wrapper<KechengwenjianEntity> wrapper);

	
	KechengwenjianView selectView(@Param("ew") Wrapper<KechengwenjianEntity> wrapper);
	

}

