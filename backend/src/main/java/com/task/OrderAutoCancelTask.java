package com.task;

import com.service.GoumaixinxiService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 线下课程订单超时任务
 * 下单后 PAY_TIMEOUT_MINUTES 分钟内未支付的订单会被自动取消，并归该课程的名额，
 * 避免用户下单后不付款把名额长期占住。
 */
@Component
public class OrderAutoCancelTask {

    private static final Logger log = LoggerFactory.getLogger(OrderAutoCancelTask.class);

    @Autowired
    private GoumaixinxiService goumaixinxiService;

    /** 每 20 秒扫描一次，尽量让名额在超时后尽快回到可售状态 */
    @Scheduled(fixedDelay = 20000L, initialDelay = 30000L)
    public void autoCancelExpiredOrders() {
        try {
            int count = goumaixinxiService.autoCancelExpired();
            if (count > 0) {
                log.info("超时未支付订单自动取消 {} 笔，名额已归还", count);
            }
        } catch (Exception e) {
            log.error("超时订单自动取消失败", e);
        }
    }
}
