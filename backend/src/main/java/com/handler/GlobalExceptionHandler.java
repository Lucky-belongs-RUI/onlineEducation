package com.handler;

import com.entity.EIException;
import com.utils.R;
import jakarta.validation.ConstraintViolationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.BindException;
import org.springframework.validation.FieldError;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.servlet.NoHandlerFoundException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import java.util.List;

/**
 * 全局异常统一处理
 * <p>
 * 约定：业务异常沿用项目既有返回结构 R（HTTP 200 + body.code 非 0），
 * 这样前端 axios 拦截器可以统一按 res.data.code 判断；
 * 资源/路由不存在则保留真实的 404 状态码，避免把 404 伪装成 200。
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    /**
     * 业务异常（含 ValidatorUtils 抛出的参数校验异常）
     */
    @ExceptionHandler(EIException.class)
    public R handleEIException(EIException e) {
        log.warn("业务异常: {}", e.getMsg());
        return R.error(e.getCode(), e.getMsg() == null ? "操作失败" : e.getMsg());
    }

    /**
     * @RequestBody 上的 @Valid 校验失败
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public R handleMethodArgumentNotValid(MethodArgumentNotValidException e) {
        String msg = firstFieldError(e.getBindingResult().getFieldErrors());
        log.warn("参数校验失败: {}", msg);
        return R.error(400, msg);
    }

    /**
     * 表单/查询参数绑定校验失败
     */
    @ExceptionHandler(BindException.class)
    public R handleBindException(BindException e) {
        String msg = firstFieldError(e.getBindingResult().getFieldErrors());
        log.warn("参数绑定失败: {}", msg);
        return R.error(400, msg);
    }

    /**
     * 方法参数上的约束注解校验失败
     */
    @ExceptionHandler(ConstraintViolationException.class)
    public R handleConstraintViolation(ConstraintViolationException e) {
        String msg = e.getConstraintViolations().stream()
                .findFirst()
                .map(v -> v.getMessage())
                .orElse("参数不合法");
        log.warn("参数校验失败: {}", msg);
        return R.error(400, msg);
    }

    /**
     * 缺少必填参数
     */
    @ExceptionHandler(MissingServletRequestParameterException.class)
    public R handleMissingParameter(MissingServletRequestParameterException e) {
        log.warn("缺少必填参数: {}", e.getParameterName());
        return R.error(400, "缺少必填参数：" + e.getParameterName());
    }

    /**
     * 参数类型不匹配
     */
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public R handleTypeMismatch(MethodArgumentTypeMismatchException e) {
        log.warn("参数类型不正确: {}={}", e.getName(), e.getValue());
        return R.error(400, "参数类型不正确：" + e.getName());
    }

    /**
     * 请求体不是合法 JSON / 无法反序列化
     */
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public R handleNotReadable(HttpMessageNotReadableException e) {
        log.warn("请求体解析失败: {}", e.getMessage());
        return R.error(400, "请求数据格式不正确");
    }

    /**
     * 请求方法不支持
     */
    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public R handleMethodNotSupported(HttpRequestMethodNotSupportedException e) {
        log.warn("请求方法不支持: {}", e.getMessage());
        return R.error(405, "不支持 " + e.getMethod() + " 请求方式");
    }

    /**
     * 上传文件超过大小限制（application.yml 中配置为 300MB）
     */
    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public R handleMaxUploadSize(MaxUploadSizeExceededException e) {
        log.warn("上传文件过大: {}", e.getMessage());
        return R.error(413, "上传文件过大，请压缩后重试");
    }

    /**
     * 唯一索引冲突（重复添加）
     */
    @ExceptionHandler(DuplicateKeyException.class)
    public R handleDuplicateKey(DuplicateKeyException e) {
        log.warn("唯一索引冲突: {}", e.getMessage());
        return R.error(500, "数据已存在，请勿重复提交");
    }

    /**
     * 字段长度、非空、外键等数据库约束冲突
     */
    @ExceptionHandler(DataIntegrityViolationException.class)
    public R handleDataIntegrity(DataIntegrityViolationException e) {
        log.warn("数据库约束冲突: {}", e.getMessage());
        return R.error(500, "数据不符合约束要求，请检查必填项与长度");
    }

    /**
     * 其他数据库访问异常（SQL 语法、连接失败等）
     */
    @ExceptionHandler(DataAccessException.class)
    public R handleDataAccess(DataAccessException e) {
        log.error("数据库访问异常", e);
        return R.error(500, "数据库操作失败，请稍后重试");
    }

    /**
     * 静态资源不存在：保留 404，避免图片等请求被误判为成功
     */
    @ExceptionHandler(NoResourceFoundException.class)
    public ResponseEntity<R> handleNoResource(NoResourceFoundException e) {
        log.debug("静态资源不存在: {}", e.getResourcePath());
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(R.error(404, "资源不存在"));
    }

    /**
     * 接口路径不存在
     */
    @ExceptionHandler(NoHandlerFoundException.class)
    public ResponseEntity<R> handleNoHandler(NoHandlerFoundException e) {
        log.warn("接口不存在: {} {}", e.getHttpMethod(), e.getRequestURL());
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(R.error(404, "接口不存在"));
    }

    /**
     * 兜底：未预料到的异常
     */
    @ExceptionHandler(Exception.class)
    public R handleException(Exception e) {
        log.error("系统异常", e);
        return R.error(500, "系统繁忙，请稍后重试");
    }

    private String firstFieldError(List<FieldError> fieldErrors) {
        if (fieldErrors.isEmpty()) {
            return "参数不合法";
        }
        FieldError error = fieldErrors.get(0);
        return error.getDefaultMessage() == null ? "参数不合法" : error.getDefaultMessage();
    }
}
