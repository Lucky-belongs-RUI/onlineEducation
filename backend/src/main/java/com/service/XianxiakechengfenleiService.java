package com.service;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.entity.XianxiakechengfenleiEntity;
import com.utils.PageUtils;

import java.util.Map;

/**
 * 线下课程分类
 */
public interface XianxiakechengfenleiService extends IService<XianxiakechengfenleiEntity> {

    PageUtils queryPage(Map<String, Object> params);

    PageUtils queryPage(Map<String, Object> params, Wrapper<XianxiakechengfenleiEntity> wrapper);

    /**
     * 同步分类到线下分类表：
     * 1) 从线上课程分类表 kechengfenlei 同步
     * 2) 补齐线下课程中已使用但未登记的分类
     * @return 本次新增的分类数量
     */
    int syncFromOnline();
}
