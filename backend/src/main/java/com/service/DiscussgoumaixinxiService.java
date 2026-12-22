package com.service;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.utils.PageUtils;
import com.entity.DiscussgoumaixinxiEntity;
import java.util.List;
import java.util.Map;
import com.entity.vo.DiscussgoumaixinxiVO;
import org.apache.ibatis.annotations.Param;
import com.entity.view.DiscussgoumaixinxiView;


/**
 * 购买信息评论表
 *
 * @author 
 * @email 
 * @date 2024-04-07 10:38:55
 */
public interface DiscussgoumaixinxiService extends IService<DiscussgoumaixinxiEntity> {

    PageUtils queryPage(Map<String, Object> params);
    
   	List<DiscussgoumaixinxiVO> selectListVO(Wrapper<DiscussgoumaixinxiEntity> wrapper);
   	
   	DiscussgoumaixinxiVO selectVO(@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);
   	
   	List<DiscussgoumaixinxiView> selectListView(Wrapper<DiscussgoumaixinxiEntity> wrapper);
   	
   	DiscussgoumaixinxiView selectView(@Param("ew") Wrapper<DiscussgoumaixinxiEntity> wrapper);
   	
   	PageUtils queryPage(Map<String, Object> params,Wrapper<DiscussgoumaixinxiEntity> wrapper);

   	

}


