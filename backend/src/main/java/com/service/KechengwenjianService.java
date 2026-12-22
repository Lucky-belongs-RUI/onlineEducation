package com.service;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.utils.PageUtils;
import com.entity.KechengwenjianEntity;
import java.util.List;
import java.util.Map;
import com.entity.vo.KechengwenjianVO;
import org.apache.ibatis.annotations.Param;
import com.entity.view.KechengwenjianView;


/**
 * 课程文件
 *
 * @author 
 * @email 
 * @date 2024-04-07 10:38:54
 */
public interface KechengwenjianService extends IService<KechengwenjianEntity> {

    PageUtils queryPage(Map<String, Object> params);
    
   	List<KechengwenjianVO> selectListVO(Wrapper<KechengwenjianEntity> wrapper);
   	
   	KechengwenjianVO selectVO(@Param("ew") Wrapper<KechengwenjianEntity> wrapper);
   	
   	List<KechengwenjianView> selectListView(Wrapper<KechengwenjianEntity> wrapper);
   	
   	KechengwenjianView selectView(@Param("ew") Wrapper<KechengwenjianEntity> wrapper);
   	
   	PageUtils queryPage(Map<String, Object> params,Wrapper<KechengwenjianEntity> wrapper);

   	

}


