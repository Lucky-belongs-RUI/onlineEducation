package com.service;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.entity.XianxiakechengEntity;
import com.utils.PageUtils;

import java.util.Map;

/**
 * 线下课程
 */
public interface XianxiakechengService extends IService<XianxiakechengEntity> {

    PageUtils queryPage(Map<String, Object> params);

    PageUtils queryPage(Map<String, Object> params, Wrapper<XianxiakechengEntity> wrapper);

    /** 扣库存，返回是否成功（false 表示库存不足） */
    boolean deductStock(Long id);

    /** 回滚库存 */
    void restoreStock(Long id);
}
