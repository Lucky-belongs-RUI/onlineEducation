package com.annotation;

import java.lang.annotation.*;

/**
 * 忽略 Token 验证
 */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface IgnoreAuth {
}
