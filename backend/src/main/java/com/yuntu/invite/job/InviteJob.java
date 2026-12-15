package com.yuntu.invite.job;

import com.yuntu.invite.service.InviteRecordMatchService;
import com.yuntu.invite.service.SettlementService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 定时任务：
 * 1. 每隔 5 分钟匹配一次 APP 注册成功的预注册记录
 * 2. 每周日晚上 23:30 执行周结算
 */
@Slf4j
@Component
public class InviteJob {

    @Autowired
    private InviteRecordMatchService matchService;

    @Autowired
    private SettlementService settlementService;

    /** 每 10 秒匹配一次（开发调试用） */
    @Scheduled(fixedDelay = 10000)
    public void matchAppRegistered() {
        try {
            int n = matchService.doMatch();
            if (n > 0) {
                log.info("匹配 APP 注册成功记录 {} 条", n);
            }
        } catch (Exception e) {
            log.error("匹配任务异常", e);
        }
    }

    /** 每周日 23:30 结算 */
    @Scheduled(cron = "0 30 23 ? * SUN")
    public void weeklySettlement() {
        try {
            settlementService.executeWeeklySettlement();
        } catch (Exception e) {
            log.error("周结算任务异常", e);
        }
    }
}
