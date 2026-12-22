package com.dao;

import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.entity.UsersEntity;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 系统用户
 */
public interface UsersDao extends BaseMapper<UsersEntity> {

    List<UsersEntity> selectListView(@Param("ew") Wrapper<UsersEntity> wrapper);

    List<UsersEntity> selectListView(IPage<?> page, @Param("ew") Wrapper<UsersEntity> wrapper);
}
