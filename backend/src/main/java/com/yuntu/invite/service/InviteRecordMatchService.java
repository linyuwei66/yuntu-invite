package com.yuntu.invite.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yuntu.invite.entity.InviteRecord;
import com.yuntu.invite.mapper.InviteRecordMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

/**
 * 预注册 ↔ APP注册 匹配服务
 */
@Slf4j
@Service
public class InviteRecordMatchService {

    @Autowired
    private InviteRecordMapper inviteRecordMapper;

    @Value("${invite.reward-per-person}")
    private BigDecimal rewardPerPerson;

    public int doMatch() {
        List<InviteRecord> matched = inviteRecordMapper.batchMatchAppRegistered(rewardPerPerson);
        return matched == null ? 0 : matched.size();
    }
}
