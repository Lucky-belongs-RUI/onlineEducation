package com.utils;

import cn.hutool.core.bean.BeanUtil;
import com.baomidou.mybatisplus.core.conditions.AbstractWrapper;
import org.apache.commons.lang3.StringUtils;

import java.util.*;

/**
 * MyBatis-Plus 工具类（3.x 适配版）
 * <p>
 * 说明：3.x 中 like/eq/ge/le/orderBy* 等条件方法定义在 AbstractWrapper 上，
 * Wrapper 接口本身只有 getSqlSegment/getCustomSqlSegment 等方法，
 * 因此这里统一以 AbstractWrapper 作为入参与返回值类型。
 */
public class MPUtil {
    public static final char UNDERLINE = '_';

    /**
     * allEq 表达式转换（带前缀）
     */
    public static Map<String, Object> allEQMapPre(Object bean, String pre) {
        Map<String, Object> map = BeanUtil.beanToMap(bean);
        return camelToUnderlineMap(map, pre);
    }

    /**
     * allEq 表达式转换
     */
    public static Map<String, Object> allEQMap(Object bean) {
        Map<String, Object> map = BeanUtil.beanToMap(bean);
        return camelToUnderlineMap(map, "");
    }

    public static AbstractWrapper allLikePre(AbstractWrapper wrapper, Object bean, String pre) {
        Map<String, Object> map = BeanUtil.beanToMap(bean);
        Map result = camelToUnderlineMap(map, pre);
        return genLike(wrapper, result);
    }

    public static AbstractWrapper allLike(AbstractWrapper wrapper, Object bean) {
        Map result = BeanUtil.beanToMap(bean, true, true);
        return genLike(wrapper, result);
    }

    public static AbstractWrapper genLike(AbstractWrapper wrapper, Map param) {
        Iterator<Map.Entry<String, Object>> it = param.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, Object> entry = it.next();
            String key = entry.getKey();
            String value = (String) entry.getValue();
            // 3.x 条件默认 AND 连接，无需再调用无参 and()
            wrapper.like(key, value);
        }
        return wrapper;
    }

    public static AbstractWrapper likeOrEq(AbstractWrapper wrapper, Object bean) {
        Map result = BeanUtil.beanToMap(bean, true, true);
        return genLikeOrEq(wrapper, result);
    }

    public static AbstractWrapper genLikeOrEq(AbstractWrapper wrapper, Map param) {
        Iterator<Map.Entry<String, Object>> it = param.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, Object> entry = it.next();
            String key = entry.getKey();
            if (entry.getValue().toString().contains("%")) {
                wrapper.like(key, entry.getValue().toString().replace("%", ""));
            } else {
                wrapper.eq(key, entry.getValue());
            }
        }
        return wrapper;
    }

    public static AbstractWrapper allEq(AbstractWrapper wrapper, Object bean) {
        Map result = BeanUtil.beanToMap(bean, true, true);
        return genEq(wrapper, result);
    }

    public static AbstractWrapper genEq(AbstractWrapper wrapper, Map param) {
        Iterator<Map.Entry<String, Object>> it = param.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, Object> entry = it.next();
            String key = entry.getKey();
            wrapper.eq(key, entry.getValue());
        }
        return wrapper;
    }

    public static AbstractWrapper between(AbstractWrapper wrapper, Map<String, Object> params) {
        for (String key : params.keySet()) {
            String columnName;
            if (key.endsWith("_start")) {
                columnName = key.substring(0, key.indexOf("_start"));
                if (StringUtils.isNotBlank(params.get(key).toString())) {
                    wrapper.ge(columnName, params.get(key));
                }
            }
            if (key.endsWith("_end")) {
                columnName = key.substring(0, key.indexOf("_end"));
                if (StringUtils.isNotBlank(params.get(key).toString())) {
                    wrapper.le(columnName, params.get(key));
                }
            }
        }
        return wrapper;
    }

    public static AbstractWrapper sort(AbstractWrapper wrapper, Map<String, Object> params) {
        List<String> orderList = new ArrayList<>();
        List<String> sortList = new ArrayList<>();
        if (params.get("order") != null && StringUtils.isNotBlank(params.get("order").toString())) {
            orderList = Arrays.asList(params.get("order").toString().split(","));
        }
        if (params.get("sort") != null && StringUtils.isNotBlank(params.get("sort").toString())) {
            sortList = Arrays.asList(params.get("sort").toString().split(","));
        }
        if (orderList.size() == sortList.size()) {
            for (int i = 0; i < orderList.size(); i++) {
                if (orderList.get(i).equalsIgnoreCase("desc")) {
                    // 3.x 用 orderByDesc / orderByAsc 替代旧版 orderDesc/orderAsc
                    wrapper.orderByDesc(sortList.get(i));
                } else {
                    wrapper.orderByAsc(sortList.get(i));
                }
            }
        }
        return wrapper;
    }

    /**
     * 驼峰转下划线
     */
    public static String camelToUnderline(String param) {
        if (param == null || "".equals(param.trim())) {
            return "";
        }
        int len = param.length();
        StringBuilder sb = new StringBuilder(len);
        for (int i = 0; i < len; i++) {
            char c = param.charAt(i);
            if (Character.isUpperCase(c)) {
                sb.append(UNDERLINE);
                sb.append(Character.toLowerCase(c));
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }

    public static Map<String, Object> camelToUnderlineMap(Map param, String pre) {
        Map<String, Object> newMap = new HashMap<>();
        Iterator<Map.Entry<String, Object>> it = param.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, Object> entry = it.next();
            String key = entry.getKey();
            String newKey = camelToUnderline(key);
            if (pre.endsWith(".")) {
                newMap.put(pre + newKey, entry.getValue());
            } else if (StringUtils.isEmpty(pre)) {
                newMap.put(newKey, entry.getValue());
            } else {
                newMap.put(pre + "." + newKey, entry.getValue());
            }
        }
        return newMap;
    }
}
