package com.controller;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.text.ParseException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Map;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Date;
import java.util.List;
import jakarta.servlet.http.HttpServletRequest;

import com.utils.ValidatorUtils;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.annotation.IgnoreAuth;

import com.entity.GoumaixinxiEntity;
import com.entity.XianxiakechengEntity;
import com.entity.view.GoumaixinxiView;

import com.service.GoumaixinxiService;
import com.service.XianxiakechengService;
import com.service.TokenService;
import com.utils.PageUtils;
import com.utils.R;
import com.utils.MPUtil;
import com.utils.MapUtils;
import com.utils.CommonUtil;
import java.io.IOException;

/**
 * 购买信息
 * 后端接口
 * @author 
 * @email 
 * @date 2024-04-07 10:38:53
 */
@RestController
@RequestMapping("/goumaixinxi")
public class GoumaixinxiController {
    @Autowired
    private GoumaixinxiService goumaixinxiService;

    @Autowired
    private XianxiakechengService xianxiakechengService;




    



    /**
     * 后端列表
     */
    @RequestMapping("/page")
    public R page(@RequestParam Map<String, Object> params,GoumaixinxiEntity goumaixinxi,
                @RequestParam(required = false) @DateTimeFormat(pattern="yyyy-MM-dd HH:mm:ss") Date goumaishijianstart,
                @RequestParam(required = false) @DateTimeFormat(pattern="yyyy-MM-dd HH:mm:ss") Date goumaishijianend,
		HttpServletRequest request){
		String tableName = request.getSession().getAttribute("tableName").toString();
		if(tableName.equals("yonghu")) {
			goumaixinxi.setZhanghao((String)request.getSession().getAttribute("username"));
		}
        QueryWrapper<GoumaixinxiEntity> ew = new QueryWrapper<GoumaixinxiEntity>();
                if(goumaishijianstart!=null) ew.ge("goumaishijian", goumaishijianstart);
                if(goumaishijianend!=null) ew.le("goumaishijian", goumaishijianend);

		PageUtils page = goumaixinxiService.queryPage(params, MPUtil.sort(MPUtil.between(MPUtil.likeOrEq(ew, goumaixinxi), params), params));

        return R.ok().put("data", page);
    }
    
    /**
     * 前端列表
     */
	@IgnoreAuth
    @RequestMapping("/list")
    public R list(@RequestParam Map<String, Object> params,GoumaixinxiEntity goumaixinxi, 
                @RequestParam(required = false) @DateTimeFormat(pattern="yyyy-MM-dd HH:mm:ss") Date goumaishijianstart,
                @RequestParam(required = false) @DateTimeFormat(pattern="yyyy-MM-dd HH:mm:ss") Date goumaishijianend,
		HttpServletRequest request){
        QueryWrapper<GoumaixinxiEntity> ew = new QueryWrapper<GoumaixinxiEntity>();
                if(goumaishijianstart!=null) ew.ge("goumaishijian", goumaishijianstart);
                if(goumaishijianend!=null) ew.le("goumaishijian", goumaishijianend);

		PageUtils page = goumaixinxiService.queryPage(params, MPUtil.sort(MPUtil.between(MPUtil.likeOrEq(ew, goumaixinxi), params), params));
        return R.ok().put("data", page);
    }



	/**
     * 列表
     */
    @RequestMapping("/lists")
    public R list( GoumaixinxiEntity goumaixinxi){
       	QueryWrapper<GoumaixinxiEntity> ew = new QueryWrapper<GoumaixinxiEntity>();
      	ew.allEq(MPUtil.allEQMapPre( goumaixinxi, "goumaixinxi")); 
        return R.ok().put("data", goumaixinxiService.selectListView(ew));
    }

	 /**
     * 查询
     */
    @RequestMapping("/query")
    public R query(GoumaixinxiEntity goumaixinxi){
        QueryWrapper< GoumaixinxiEntity> ew = new QueryWrapper< GoumaixinxiEntity>();
 		ew.allEq(MPUtil.allEQMapPre( goumaixinxi, "goumaixinxi")); 
		GoumaixinxiView goumaixinxiView =  goumaixinxiService.selectView(ew);
		return R.ok("查询购买信息成功").put("data", goumaixinxiView);
    }
	
    /**
     * 后端详情
     */
    @RequestMapping("/info/{id}")
    public R info(@PathVariable("id") Long id){
        GoumaixinxiEntity goumaixinxi = goumaixinxiService.getById(id);
        return R.ok().put("data", goumaixinxi);
    }

    /**
     * 前端详情
     */
	@IgnoreAuth
    @RequestMapping("/detail/{id}")
    public R detail(@PathVariable("id") Long id){
        GoumaixinxiEntity goumaixinxi = goumaixinxiService.getById(id);
        return R.ok().put("data", goumaixinxi);
    }
    



    /**
     * 后端保存
     */
    @RequestMapping("/save")
    @Transactional
    public R save(@RequestBody GoumaixinxiEntity goumaixinxi, HttpServletRequest request){
    	//ValidatorUtils.validateEntity(goumaixinxi);
        return createOrder(goumaixinxi);
    }
    
    /**
     * 前端保存
     */
    @RequestMapping("/add")
    @Transactional
    public R add(@RequestBody GoumaixinxiEntity goumaixinxi, HttpServletRequest request){
    	//ValidatorUtils.validateEntity(goumaixinxi);
        return createOrder(goumaixinxi);
    }

    /**
     * 下单统一入口
     * 线下课程：校验上课时间、扣减库存（条件更新，避免超卖）
     * 线上课程：维持原有逻辑
     */
    private R createOrder(GoumaixinxiEntity goumaixinxi) {
        String table = goumaixinxi.getCrosstable();
        if (StringUtils.isBlank(table)) {
            table = "kechengxinxi";
        }
        goumaixinxi.setCrosstable(table);

        if (!"xianxiakecheng".equals(table)) {
            goumaixinxiService.save(goumaixinxi);
            return R.ok();
        }

        Long courseId = goumaixinxi.getCrossrefid();
        if (courseId == null) {
            return R.error("缺少课程信息，请从课程详情页重新下单");
        }
        XianxiakechengEntity course = xianxiakechengService.getById(courseId);
        if (course == null) {
            return R.error("课程不存在或已下架");
        }
        if (course.getShangkeshijian() != null && course.getShangkeshijian().before(new Date())) {
            return R.error("该课程已过上课时间，无法购买");
        }
        // 名称/价格以库中数据为准，避免前端篡改
        goumaixinxi.setKechengmingcheng(course.getKechengmingcheng());
        goumaixinxi.setKechengfenlei(course.getKechengfenlei());
        goumaixinxi.setKechengtupian(course.getKechengtupian());
        goumaixinxi.setKechengjiage(course.getKechengjiage());
        if (goumaixinxi.getGoumaishijian() == null) {
            // 购买时间缺失时补当前时间，保证后台按购买时间排序能正常展示
            goumaixinxi.setGoumaishijian(new Date());
        }
        if (!xianxiakechengService.deductStock(courseId)) {
            return R.error("该课程名额已售罄");
        }
        goumaixinxiService.save(goumaixinxi);
        return R.ok();
    }





    /**
     * 修改
     */
    @RequestMapping("/update")
    @Transactional
    public R update(@RequestBody GoumaixinxiEntity goumaixinxi, HttpServletRequest request){
        //ValidatorUtils.validateEntity(goumaixinxi);
        goumaixinxiService.updateById(goumaixinxi);//全部更新
        return R.ok();
    }

    /**
     * 支付订单
     * 用条件更新（仅当订单仍为未支付时才置为已支付），避免与「超时自动取消」并发时
     * 出现订单已被取消、名额已归还却又被置为已支付的情况。
     */
    @RequestMapping("/pay")
    @Transactional
    public R pay(@RequestBody Map<String, Object> params, HttpServletRequest request) {
        Long id = toLong(params.get("id"));
        if (id == null) {
            return R.error("订单不存在，请重新下单");
        }
        GoumaixinxiEntity order = goumaixinxiService.getById(id);
        if (order == null) {
            return R.error("订单不存在，请重新下单");
        }
        if ("已支付".equals(order.getIspay())) {
            return R.error("该订单已支付，请勿重复支付");
        }
        if (GoumaixinxiService.STATUS_CANCELED.equals(order.getIspay())) {
            return R.error("订单已超时取消，名额已释放，请重新下单");
        }
        if ("xianxiakecheng".equals(order.getCrosstable())) {
            UpdateWrapper<GoumaixinxiEntity> uw = new UpdateWrapper<>();
            uw.eq("id", id).eq("ispay", "未支付").set("ispay", "已支付");
            if (!goumaixinxiService.update(uw)) {
                return R.error("订单已超时取消，名额已释放，请重新下单");
            }
            return R.ok();
        }
        order.setIspay("已支付");
        goumaixinxiService.updateById(order);
        return R.ok();
    }

    /**
     * 取消订单（用户自行取消 / 线下课程释放名额）
     * 仅未支付订单可取消；线下课程取消后归还名额。
     */
    @RequestMapping("/cancel")
    @Transactional
    public R cancel(@RequestBody Map<String, Object> params, HttpServletRequest request) {
        Long id = toLong(params.get("id"));
        if (id == null) {
            return R.error("订单不存在");
        }
        Long userid = null;
        Object tableName = request.getSession().getAttribute("tableName");
        if (!"users".equals(String.valueOf(tableName))) {
            userid = toLong(request.getSession().getAttribute("userId"));
        }
        int result = goumaixinxiService.cancelOrder(id, userid);
        if (result == 1) {
            return R.ok().put("msg", "订单已取消，名额已释放");
        }
        if (result == -1) {
            return R.error("订单已支付，不能取消");
        }
        if (result == -2) {
            return R.error("无权操作该订单");
        }
        if (result == -3) {
            return R.error("订单已取消，无需重复操作");
        }
        return R.error("订单不存在");
    }

    private Long toLong(Object value) {
        if (value == null || StringUtils.isBlank(String.valueOf(value))) {
            return null;
        }
        try {
            return Long.valueOf(String.valueOf(value).trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }



    

    /**
     * 删除
     * 线下课程订单删除时归还名额：订单记录被删除即代表该笔报名作废（取消/退课），
     * 名额需释放回课程，否则剩余库存会永久性减少。
     * 「已取消」的订单在取消时已经归还过名额，删除时不再重复归还。
     */
    @RequestMapping("/delete")
    @Transactional
    public R delete(@RequestBody Long[] ids){
        List<GoumaixinxiEntity> orders = goumaixinxiService.listByIds(Arrays.asList(ids));
        for (GoumaixinxiEntity order : orders) {
            if ("xianxiakecheng".equals(order.getCrosstable())
                    && order.getCrossrefid() != null
                    && !GoumaixinxiService.STATUS_CANCELED.equals(order.getIspay())) {
                xianxiakechengService.restoreStock(order.getCrossrefid());
            }
        }
        goumaixinxiService.removeByIds(Arrays.asList(ids));
        return R.ok();
    }
    
	










}

