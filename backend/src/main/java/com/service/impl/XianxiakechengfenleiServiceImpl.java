package com.service.impl;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.dao.XianxiakechengfenleiDao;
import com.entity.KechengfenleiEntity;
import com.entity.XianxiakechengEntity;
import com.entity.XianxiakechengfenleiEntity;
import com.service.KechengfenleiService;
import com.service.XianxiakechengService;
import com.service.XianxiakechengfenleiService;
import com.utils.PageUtils;
import com.utils.Query;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

/**
 * 线下课程分类
 */
@Service("xianxiakechengfenleiService")
public class XianxiakechengfenleiServiceImpl
        extends ServiceImpl<XianxiakechengfenleiDao, XianxiakechengfenleiEntity>
        implements XianxiakechengfenleiService {

    @Autowired
    private KechengfenleiService kechengfenleiService;

    @Autowired
    private XianxiakechengService xianxiakechengService;

    @Override
    public PageUtils queryPage(Map<String, Object> params) {
        Page<XianxiakechengfenleiEntity> page = this.page(
                new Query<XianxiakechengfenleiEntity>(params).getPage(),
                new QueryWrapper<>()
        );
        return new PageUtils(page);
    }

    @Override
    public PageUtils queryPage(Map<String, Object> params, Wrapper<XianxiakechengfenleiEntity> wrapper) {
        Page<XianxiakechengfenleiEntity> page = new Query<XianxiakechengfenleiEntity>(params).getPage();
        return new PageUtils(this.page(page, wrapper));
    }

    @Override
    @Transactional
    public int syncFromOnline() {
        int added = 0;

        // 1) 线上课程分类表 -> 线下分类表
        List<KechengfenleiEntity> onlineList = kechengfenleiService.list();
        for (KechengfenleiEntity item : onlineList) {
            if (insertIfAbsent(item.getKechengfenlei())) {
                added++;
            }
        }

        // 2) 线下课程里已使用但尚未登记的分类，一并补齐
        List<XianxiakechengEntity> courses = xianxiakechengService.list(
                new QueryWrapper<XianxiakechengEntity>().select("kechengfenlei").groupBy("kechengfenlei"));
        for (XianxiakechengEntity course : courses) {
            if (insertIfAbsent(course.getKechengfenlei())) {
                added++;
            }
        }
        return added;
    }

    private boolean insertIfAbsent(String name) {
        if (StringUtils.isBlank(name)) {
            return false;
        }
        String value = name.trim();
        long exist = this.count(new QueryWrapper<XianxiakechengfenleiEntity>().eq("kechengfenlei", value));
        if (exist > 0) {
            return false;
        }
        XianxiakechengfenleiEntity entity = new XianxiakechengfenleiEntity();
        entity.setKechengfenlei(value);
        this.save(entity);
        return true;
    }
}
