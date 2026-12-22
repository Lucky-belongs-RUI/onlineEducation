package com.dao;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.entity.XianxiakechengEntity;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

/**
 * 线下课程
 */
public interface XianxiakechengDao extends BaseMapper<XianxiakechengEntity> {

    /**
     * 扣减库存：条件更新保证并发下不会卖超（库存不会变成负数）
     * @return 1 扣减成功；0 库存不足
     */
    @Update("UPDATE xianxiakecheng SET kucun = kucun - 1 WHERE id = #{id} AND kucun > 0")
    int deductStock(@Param("id") Long id);

    /**
     * 归还库存（订单被删除时回滚）
     */
    @Update("UPDATE xianxiakecheng SET kucun = kucun + 1 WHERE id = #{id}")
    int restoreStock(@Param("id") Long id);
}
