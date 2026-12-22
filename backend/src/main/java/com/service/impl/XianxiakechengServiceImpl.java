package com.service.impl;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.dao.XianxiakechengDao;
import com.entity.XianxiakechengEntity;
import com.service.XianxiakechengService;
import com.utils.PageUtils;
import com.utils.Query;
import org.springframework.stereotype.Service;

import java.util.Map;

/**
 * 线下课程
 */
@Service("xianxiakechengService")
public class XianxiakechengServiceImpl extends ServiceImpl<XianxiakechengDao, XianxiakechengEntity>
        implements XianxiakechengService {

    @Override
    public PageUtils queryPage(Map<String, Object> params) {
        Page<XianxiakechengEntity> page = this.page(
                new Query<XianxiakechengEntity>(params).getPage(),
                new QueryWrapper<>()
        );
        return new PageUtils(page);
    }

    @Override
    public PageUtils queryPage(Map<String, Object> params, Wrapper<XianxiakechengEntity> wrapper) {
        Page<XianxiakechengEntity> page = new Query<XianxiakechengEntity>(params).getPage();
        return new PageUtils(this.page(page, wrapper));
    }

    @Override
    public boolean deductStock(Long id) {
        return baseMapper.deductStock(id) > 0;
    }

    @Override
    public void restoreStock(Long id) {
        baseMapper.restoreStock(id);
    }
}
