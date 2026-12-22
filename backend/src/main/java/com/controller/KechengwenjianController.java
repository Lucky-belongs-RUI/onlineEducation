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
import com.annotation.IgnoreAuth;

import com.entity.KechengwenjianEntity;
import com.entity.view.KechengwenjianView;

import com.service.KechengwenjianService;
import com.service.TokenService;
import com.utils.PageUtils;
import com.utils.R;
import com.utils.MPUtil;
import com.utils.MapUtils;
import com.utils.CommonUtil;
import java.io.IOException;

/**
 * 课程文件
 * 后端接口
 * @author 
 * @email 
 * @date 2024-04-07 10:38:54
 */
@RestController
@RequestMapping("/kechengwenjian")
public class KechengwenjianController {
    @Autowired
    private KechengwenjianService kechengwenjianService;




    



    /**
     * 后端列表
     */
    @RequestMapping("/page")
    public R page(@RequestParam Map<String, Object> params,KechengwenjianEntity kechengwenjian,
		HttpServletRequest request){
		String tableName = request.getSession().getAttribute("tableName").toString();
		if(tableName.equals("yonghu")) {
			kechengwenjian.setZhanghao((String)request.getSession().getAttribute("username"));
		}
        QueryWrapper<KechengwenjianEntity> ew = new QueryWrapper<KechengwenjianEntity>();

		PageUtils page = kechengwenjianService.queryPage(params, MPUtil.sort(MPUtil.between(MPUtil.likeOrEq(ew, kechengwenjian), params), params));

        return R.ok().put("data", page);
    }
    
    /**
     * 前端列表
     */
	@IgnoreAuth
    @RequestMapping("/list")
    public R list(@RequestParam Map<String, Object> params,KechengwenjianEntity kechengwenjian, 
		HttpServletRequest request){
        QueryWrapper<KechengwenjianEntity> ew = new QueryWrapper<KechengwenjianEntity>();

		PageUtils page = kechengwenjianService.queryPage(params, MPUtil.sort(MPUtil.between(MPUtil.likeOrEq(ew, kechengwenjian), params), params));
        return R.ok().put("data", page);
    }



	/**
     * 列表
     */
    @RequestMapping("/lists")
    public R list( KechengwenjianEntity kechengwenjian){
       	QueryWrapper<KechengwenjianEntity> ew = new QueryWrapper<KechengwenjianEntity>();
      	ew.allEq(MPUtil.allEQMapPre( kechengwenjian, "kechengwenjian")); 
        return R.ok().put("data", kechengwenjianService.selectListView(ew));
    }

	 /**
     * 查询
     */
    @RequestMapping("/query")
    public R query(KechengwenjianEntity kechengwenjian){
        QueryWrapper< KechengwenjianEntity> ew = new QueryWrapper< KechengwenjianEntity>();
 		ew.allEq(MPUtil.allEQMapPre( kechengwenjian, "kechengwenjian")); 
		KechengwenjianView kechengwenjianView =  kechengwenjianService.selectView(ew);
		return R.ok("查询课程文件成功").put("data", kechengwenjianView);
    }
	
    /**
     * 后端详情
     */
    @RequestMapping("/info/{id}")
    public R info(@PathVariable("id") Long id){
        KechengwenjianEntity kechengwenjian = kechengwenjianService.getById(id);
        return R.ok().put("data", kechengwenjian);
    }

    /**
     * 前端详情
     */
	@IgnoreAuth
    @RequestMapping("/detail/{id}")
    public R detail(@PathVariable("id") Long id){
        KechengwenjianEntity kechengwenjian = kechengwenjianService.getById(id);
        return R.ok().put("data", kechengwenjian);
    }
    



    /**
     * 后端保存
     */
    @RequestMapping("/save")
    public R save(@RequestBody KechengwenjianEntity kechengwenjian, HttpServletRequest request){
    	//ValidatorUtils.validateEntity(kechengwenjian);
        kechengwenjianService.save(kechengwenjian);
        return R.ok();
    }
    
    /**
     * 前端保存
     */
    @RequestMapping("/add")
    public R add(@RequestBody KechengwenjianEntity kechengwenjian, HttpServletRequest request){
    	//ValidatorUtils.validateEntity(kechengwenjian);
        kechengwenjianService.save(kechengwenjian);
        return R.ok();
    }





    /**
     * 修改
     */
    @RequestMapping("/update")
    @Transactional
    public R update(@RequestBody KechengwenjianEntity kechengwenjian, HttpServletRequest request){
        //ValidatorUtils.validateEntity(kechengwenjian);
        kechengwenjianService.updateById(kechengwenjian);//全部更新
        return R.ok();
    }



    

    /**
     * 删除
     */
    @RequestMapping("/delete")
    public R delete(@RequestBody Long[] ids){
        kechengwenjianService.removeByIds(Arrays.asList(ids));
        return R.ok();
    }
    
	










}

