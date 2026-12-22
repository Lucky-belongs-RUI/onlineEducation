package com.dao;

import com.entity.AboutusEntity;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import java.util.List;
import java.util.Map;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;

import org.apache.ibatis.annotations.Param;
import com.entity.vo.AboutusVO;
import com.entity.view.AboutusView;


/**
 * 关于我们
 * 
 * @author 
 * @email 
 * @date 2024-04-07 10:38:54
 */
public interface AboutusDao extends BaseMapper<AboutusEntity> {
	
	List<AboutusVO> selectListVO(@Param("ew") Wrapper<AboutusEntity> wrapper);
	
	AboutusVO selectVO(@Param("ew") Wrapper<AboutusEntity> wrapper);
	
	List<AboutusView> selectListView(@Param("ew") Wrapper<AboutusEntity> wrapper);

	List<AboutusView> selectListView(IPage<?> page,@Param("ew") Wrapper<AboutusEntity> wrapper);

	
	AboutusView selectView(@Param("ew") Wrapper<AboutusEntity> wrapper);
	

}

