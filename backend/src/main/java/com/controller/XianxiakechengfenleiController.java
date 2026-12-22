package com.controller;

import com.annotation.IgnoreAuth;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.entity.XianxiakechengfenleiEntity;
import com.service.XianxiakechengfenleiService;
import com.utils.MPUtil;
import com.utils.PageUtils;
import com.utils.R;
import jakarta.servlet.http.HttpServletRequest;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Arrays;
import java.util.List;
import java.util.Map;

/**
 * 线下课程分类
 */
@RestController
@RequestMapping("/xianxiakechengfenlei")
public class XianxiakechengfenleiController {

    @Autowired
    private XianxiakechengfenleiService xianxiakechengfenleiService;

    /**
     * 后端列表
     */
    @RequestMapping("/page")
    public R page(@RequestParam Map<String, Object> params, XianxiakechengfenleiEntity xianxiakechengfenlei,
                  HttpServletRequest request) {
        QueryWrapper<XianxiakechengfenleiEntity> ew = new QueryWrapper<>();
        PageUtils page = xianxiakechengfenleiService.queryPage(params,
                MPUtil.sort(MPUtil.between(MPUtil.likeOrEq(ew, xianxiakechengfenlei), params), params));
        return R.ok().put("data", page);
    }

    /**
     * 前端列表（公开）
     */
    @IgnoreAuth
    @RequestMapping("/list")
    public R list(@RequestParam Map<String, Object> params, XianxiakechengfenleiEntity xianxiakechengfenlei,
                  HttpServletRequest request) {
        QueryWrapper<XianxiakechengfenleiEntity> ew = new QueryWrapper<>();
        ew.orderByAsc("id");
        PageUtils page = xianxiakechengfenleiService.queryPage(params,
                MPUtil.sort(MPUtil.between(MPUtil.likeOrEq(ew, xianxiakechengfenlei), params), params));
        return R.ok().put("data", page);
    }

    /**
     * 下拉数据（前端/管理端共用，按 id 升序）
     */
    @IgnoreAuth
    @RequestMapping("/options")
    public R options() {
        List<XianxiakechengfenleiEntity> list = xianxiakechengfenleiService.list(
                new QueryWrapper<XianxiakechengfenleiEntity>().orderByAsc("id"));
        return R.ok().put("data", list);
    }

    /**
     * 详情
     */
    @RequestMapping("/info/{id}")
    public R info(@PathVariable("id") Long id) {
        return R.ok().put("data", xianxiakechengfenleiService.getById(id));
    }

    /**
     * 新增
     */
    @RequestMapping("/save")
    public R save(@RequestBody XianxiakechengfenleiEntity xianxiakechengfenlei, HttpServletRequest request) {
        if (StringUtils.isBlank(xianxiakechengfenlei.getKechengfenlei())) {
            return R.error("分类名称不能为空");
        }
        String name = xianxiakechengfenlei.getKechengfenlei().trim();
        if (xianxiakechengfenleiService.count(
                new QueryWrapper<XianxiakechengfenleiEntity>().eq("kechengfenlei", name)) > 0) {
            return R.error("该线下课程分类已存在");
        }
        xianxiakechengfenlei.setKechengfenlei(name);
        xianxiakechengfenleiService.save(xianxiakechengfenlei);
        return R.ok();
    }

    /**
     * 修改
     */
    @RequestMapping("/update")
    @Transactional
    public R update(@RequestBody XianxiakechengfenleiEntity xianxiakechengfenlei, HttpServletRequest request) {
        if (StringUtils.isBlank(xianxiakechengfenlei.getKechengfenlei())) {
            return R.error("分类名称不能为空");
        }
        String name = xianxiakechengfenlei.getKechengfenlei().trim();
        if (xianxiakechengfenleiService.count(new QueryWrapper<XianxiakechengfenleiEntity>()
                .ne("id", xianxiakechengfenlei.getId())
                .eq("kechengfenlei", name)) > 0) {
            return R.error("该线下课程分类已存在");
        }
        xianxiakechengfenlei.setKechengfenlei(name);
        xianxiakechengfenleiService.updateById(xianxiakechengfenlei);
        return R.ok();
    }

    /**
     * 删除
     */
    @RequestMapping("/delete")
    public R delete(@RequestBody Long[] ids) {
        xianxiakechengfenleiService.removeByIds(Arrays.asList(ids));
        return R.ok();
    }

    /**
     * 同步线上课程分类（并补齐线下课程已使用的分类）
     */
    @RequestMapping("/sync")
    @Transactional
    public R sync() {
        int added = xianxiakechengfenleiService.syncFromOnline();
        return R.ok().put("data", added).put("msg", added > 0 ? "已同步 " + added + " 个分类" : "没有需要同步的新分类");
    }
}
