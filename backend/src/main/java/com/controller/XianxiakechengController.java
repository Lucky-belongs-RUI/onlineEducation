package com.controller;

import com.annotation.IgnoreAuth;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.entity.XianxiakechengEntity;
import com.entity.XianxiakechengfenleiEntity;
import com.service.XianxiakechengService;
import com.service.XianxiakechengfenleiService;
import com.utils.MPUtil;
import com.utils.PageUtils;
import com.utils.R;
import jakarta.servlet.http.HttpServletRequest;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Date;
import java.util.List;
import java.util.Map;

/**
 * 线下课程
 * 后台可维护课程、库存、上课时间与上课地址；前台可浏览并在开课前购买
 */
@RestController
@RequestMapping("/xianxiakecheng")
public class XianxiakechengController {

    @Autowired
    private XianxiakechengService xianxiakechengService;

    @Autowired
    private XianxiakechengfenleiService xianxiakechengfenleiService;

    /**
     * 后台列表
     */
    @RequestMapping("/page")
    public R page(@RequestParam Map<String, Object> params, XianxiakechengEntity xianxiakecheng,
                  HttpServletRequest request) {
        QueryWrapper<XianxiakechengEntity> ew = new QueryWrapper<>();
        PageUtils page = xianxiakechengService.queryPage(params,
                MPUtil.sort(MPUtil.likeOrEq(ew, xianxiakecheng), params));
        return R.ok().put("data", page);
    }

    /**
     * 前台列表（无需登录）
     */
    @IgnoreAuth
    @RequestMapping("/list")
    public R list(@RequestParam Map<String, Object> params, XianxiakechengEntity xianxiakecheng) {
        QueryWrapper<XianxiakechengEntity> ew = new QueryWrapper<>();
        ew.orderByDesc("addtime");
        PageUtils page = xianxiakechengService.queryPage(params, MPUtil.likeOrEq(ew, xianxiakecheng));
        return R.ok().put("data", page);
    }

    /**
     * 详情
     */
    @IgnoreAuth
    @RequestMapping("/info/{id}")
    public R info(@PathVariable("id") Long id) {
        XianxiakechengEntity entity = xianxiakechengService.getById(id);
        if (entity == null) {
            return R.error("课程不存在");
        }
        return R.ok().put("data", entity);
    }

    /**
     * 后台新增
     */
    @RequestMapping("/save")
    public R save(@RequestBody XianxiakechengEntity xianxiakecheng, HttpServletRequest request) {
        if (xianxiakecheng.getKucun() == null) {
            xianxiakecheng.setKucun(0);
        }
        if (xianxiakecheng.getStoreupnum() == null) {
            xianxiakecheng.setStoreupnum(0);
        }
        xianxiakechengService.save(xianxiakecheng);
        return R.ok();
    }

    /**
     * 后台修改
     */
    @RequestMapping("/update")
    public R update(@RequestBody XianxiakechengEntity xianxiakecheng, HttpServletRequest request) {
        xianxiakechengService.updateById(xianxiakecheng);
        return R.ok();
    }

    /**
     * 后台删除
     */
    @RequestMapping("/delete")
    public R delete(@RequestBody Long[] ids) {
        xianxiakechengService.removeByIds(Arrays.asList(ids));
        return R.ok();
    }

    /**
     * 分类列表（前台筛选、后台下拉共用）
     * 以「线下课程分类」表为准，保证没有课程的分类也能看到；
     * 同时补齐历史课程里已使用但未登记的分类，避免筛选项丢失。
     */
    @IgnoreAuth
    @RequestMapping("/categories")
    public R categories() {
        List<String> names = new ArrayList<>();
        List<XianxiakechengfenleiEntity> fenleiList = xianxiakechengfenleiService.list(
                new QueryWrapper<XianxiakechengfenleiEntity>().orderByAsc("id"));
        for (XianxiakechengfenleiEntity item : fenleiList) {
            if (StringUtils.isNotBlank(item.getKechengfenlei()) && !names.contains(item.getKechengfenlei().trim())) {
                names.add(item.getKechengfenlei().trim());
            }
        }
        List<Object> used = xianxiakechengService.listObjs(
                new QueryWrapper<XianxiakechengEntity>()
                        .select("DISTINCT kechengfenlei")
                        .isNotNull("kechengfenlei")
                        .ne("kechengfenlei", "")
        );
        for (Object obj : used) {
            String name = obj == null ? "" : String.valueOf(obj).trim();
            if (StringUtils.isNotBlank(name) && !names.contains(name)) {
                names.add(name);
            }
        }
        return R.ok().put("data", names);
    }

    /**
     * 剩余库存（前台详情轮询用，纯查询不做扣减）
     */
    @IgnoreAuth
    @RequestMapping("/stock/{id}")
    public R stock(@PathVariable("id") Long id) {
        XianxiakechengEntity entity = xianxiakechengService.getById(id);
        if (entity == null) {
            return R.error("课程不存在");
        }
        boolean expired = entity.getShangkeshijian() != null && entity.getShangkeshijian().before(new Date());
        return R.ok()
                .put("kucun", entity.getKucun())
                .put("expired", expired)
                .put("shangkeshijian", entity.getShangkeshijian());
    }
}
