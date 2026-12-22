package com.entity.view;

import com.entity.KechengwenjianEntity;

import com.baomidou.mybatisplus.annotation.TableName;
import org.springframework.beans.BeanUtils;
import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;

import java.io.Serializable;
import com.utils.EncryptUtil;
 

/**
 * 课程文件
 * 后端返回视图实体辅助类   
 * （通常后端关联的表或者自定义的字段需要返回使用）
 * @author 
 * @email 
 * @date 2024-04-07 10:38:54
 */
@TableName("kechengwenjian")
public class KechengwenjianView  extends KechengwenjianEntity implements Serializable {
	private static final long serialVersionUID = 1L;

	public KechengwenjianView(){
	}
 
 	public KechengwenjianView(KechengwenjianEntity kechengwenjianEntity){
 	try {
			BeanUtils.copyProperties(kechengwenjianEntity, this);
		} catch (RuntimeException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
 		
	}


}

