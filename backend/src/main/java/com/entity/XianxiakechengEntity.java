package com.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.springframework.format.annotation.DateTimeFormat;

import java.io.Serializable;
import java.util.Date;

/**
 * 线下课程
 * 与线上课程（kechengxinxi）并列的第二个课程品类：有库存、有上课时间、有上课地址
 */
@TableName("xianxiakecheng")
public class XianxiakechengEntity implements Serializable {
    private static final long serialVersionUID = 1L;

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 课程名称 */
    private String kechengmingcheng;

    /** 课程分类 */
    private String kechengfenlei;

    /** 课程图片 */
    private String kechengtupian;

    /** 课程价格 */
    private Integer kechengjiage;

    /** 剩余库存：每成交一单 -1 */
    private Integer kucun;

    /** 上课时间：到点后不可再购买 */
    @JsonFormat(locale = "zh", timezone = "GMT+8", pattern = "yyyy-MM-dd HH:mm:ss")
    @DateTimeFormat
    private Date shangkeshijian;

    /** 上课地址 */
    private String shangkedizhi;

    /** 课程描述 */
    private String kechengjianjie;

    /** 发布日期 */
    @JsonFormat(locale = "zh", timezone = "GMT+8", pattern = "yyyy-MM-dd")
    @DateTimeFormat
    private Date faburiqi;

    /** 收藏数 */
    private Integer storeupnum;

    @JsonFormat(locale = "zh", timezone = "GMT+8", pattern = "yyyy-MM-dd HH:mm:ss")
    @DateTimeFormat
    private Date addtime;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getKechengmingcheng() {
        return kechengmingcheng;
    }

    public void setKechengmingcheng(String kechengmingcheng) {
        this.kechengmingcheng = kechengmingcheng;
    }

    public String getKechengfenlei() {
        return kechengfenlei;
    }

    public void setKechengfenlei(String kechengfenlei) {
        this.kechengfenlei = kechengfenlei;
    }

    public String getKechengtupian() {
        return kechengtupian;
    }

    public void setKechengtupian(String kechengtupian) {
        this.kechengtupian = kechengtupian;
    }

    public Integer getKechengjiage() {
        return kechengjiage;
    }

    public void setKechengjiage(Integer kechengjiage) {
        this.kechengjiage = kechengjiage;
    }

    public Integer getKucun() {
        return kucun;
    }

    public void setKucun(Integer kucun) {
        this.kucun = kucun;
    }

    public Date getShangkeshijian() {
        return shangkeshijian;
    }

    public void setShangkeshijian(Date shangkeshijian) {
        this.shangkeshijian = shangkeshijian;
    }

    public String getShangkedizhi() {
        return shangkedizhi;
    }

    public void setShangkedizhi(String shangkedizhi) {
        this.shangkedizhi = shangkedizhi;
    }

    public String getKechengjianjie() {
        return kechengjianjie;
    }

    public void setKechengjianjie(String kechengjianjie) {
        this.kechengjianjie = kechengjianjie;
    }

    public Date getFaburiqi() {
        return faburiqi;
    }

    public void setFaburiqi(Date faburiqi) {
        this.faburiqi = faburiqi;
    }

    public Integer getStoreupnum() {
        return storeupnum;
    }

    public void setStoreupnum(Integer storeupnum) {
        this.storeupnum = storeupnum;
    }

    public Date getAddtime() {
        return addtime;
    }

    public void setAddtime(Date addtime) {
        this.addtime = addtime;
    }
}
