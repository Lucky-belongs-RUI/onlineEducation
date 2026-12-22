package com.dao;

import com.entity.KechengfenleiEntity;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import java.util.List;
import java.util.Map;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;

import org.apache.ibatis.annotations.Param;
import com.entity.vo.KechengfenleiVO;
import com.entity.view.KechengfenleiView;


/**
 * 课程分类
 * 
 * @author 
 * @email 
 * @date 2024-04-07 10:38:53
 */
public interface KechengfenleiDao extends BaseMapper<KechengfenleiEntity> {
	
	List<KechengfenleiVO> selectListVO(@Param("ew") Wrapper<KechengfenleiEntity> wrapper);
	
	KechengfenleiVO selectVO(@Param("ew") Wrapper<KechengfenleiEntity> wrapper);
	
	List<KechengfenleiView> selectListView(@Param("ew") Wrapper<KechengfenleiEntity> wrapper);

	List<KechengfenleiView> selectListView(IPage<?> page,@Param("ew") Wrapper<KechengfenleiEntity> wrapper);

	
	KechengfenleiView selectView(@Param("ew") Wrapper<KechengfenleiEntity> wrapper);
	

}

