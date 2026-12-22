package com.service;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.utils.PageUtils;
import com.entity.GoumaixinxiEntity;
import java.util.List;
import java.util.Map;
import com.entity.vo.GoumaixinxiVO;
import org.apache.ibatis.annotations.Param;
import com.entity.view.GoumaixinxiView;


/**
 * 购买信息
 *
 * @author 
 * @email 
 * @date 2024-04-07 10:38:53
 */
public interface GoumaixinxiService extends IService<GoumaixinxiEntity> {

    PageUtils queryPage(Map<String, Object> params);
    
   	List<GoumaixinxiVO> selectListVO(Wrapper<GoumaixinxiEntity> wrapper);
   	
   	GoumaixinxiVO selectVO(@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);
   	
   	List<GoumaixinxiView> selectListView(Wrapper<GoumaixinxiEntity> wrapper);
   	
   	GoumaixinxiView selectView(@Param("ew") Wrapper<GoumaixinxiEntity> wrapper);
   	
   	PageUtils queryPage(Map<String, Object> params,Wrapper<GoumaixinxiEntity> wrapper);

   	/** 未支付订单支付超时时间（分钟），超时后自动取消并释放名额 */
   	int PAY_TIMEOUT_MINUTES = 1;

   	/** 订单状态：已取消 */
   	String STATUS_CANCELED = "已取消";

   	/**
   	 * 取消订单（仅限未支付），线下课程会同时归还名额
   	 * @param id 订单 id
   	 * @param userid 当前登录用户 id，传 null 表示后台/系统操作不做归属校验
   	 * @return 1 取消成功；0 订单不存在；-1 订单已支付不可取消；-2 无权操作该订单；-3 该订单已取消
   	 */
   	int cancelOrder(Long id, Long userid);

   	/**
   	 * 自动取消超时未支付订单并释放名额
   	 * @return 本次取消的订单数量
   	 */
   	int autoCancelExpired();


}


