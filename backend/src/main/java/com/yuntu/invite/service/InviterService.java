package com.yuntu.invite.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yuntu.invite.common.BizException;
import com.yuntu.invite.dto.InviterLoginDTO;
import com.yuntu.invite.dto.PreRegisterDTO;
import com.yuntu.invite.entity.Inviter;
import com.yuntu.invite.entity.InviteRecord;
import com.yuntu.invite.mapper.InviterMapper;
import com.yuntu.invite.mapper.InviteRecordMapper;
import com.yuntu.invite.vo.InviterCenterVO;
import com.yuntu.invite.vo.InviteRecordVO;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.time.temporal.TemporalAdjusters;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
public class InviterService {

    @Autowired
    private InviterMapper inviterMapper;

    @Autowired
    private InviteRecordMapper inviteRecordMapper;

    @Value("${invite.reward-per-person}")
    private BigDecimal rewardPerPerson;

    @Value("${invite.invite-base-url}")
    private String inviteBaseUrl;

    /**
     * 邀请人"登录"：仅输入手机号即可，不存在则自动创建
     */
    @Transactional
    public Inviter loginOrCreate(InviterLoginDTO dto) {
        Inviter inviter = inviterMapper.selectOne(
                new LambdaQueryWrapper<Inviter>().eq(Inviter::getPhone, dto.getPhone()));
        if (inviter == null) {
            inviter = new Inviter();
            inviter.setPhone(dto.getPhone());
            inviter.setTotalInvites(0);
            inviter.setTotalReward(BigDecimal.ZERO);
            inviter.setPendingReward(BigDecimal.ZERO);
            inviter.setStatus(1);
            inviterMapper.insert(inviter);
            log.info("新邀请人注册：phone={}, inviteCode={}", inviter.getPhone(), inviter.getInviteCode());
        }
        return inviter;
    }

    /**
     * 预注册：新用户填写手机号与邀请码绑定
     */
    @Transactional
    public InviteRecord preRegister(PreRegisterDTO dto) {
        Inviter inviter = inviterMapper.selectOne(
                new LambdaQueryWrapper<Inviter>().eq(Inviter::getInviteCode, dto.getInviteCode()));
        if (inviter == null || inviter.getStatus() != 1) {
            throw new BizException("邀请码无效");
        }
        // 幂等：已存在待匹配记录则直接返回
        InviteRecord exist = inviteRecordMapper.selectOne(
                new LambdaQueryWrapper<InviteRecord>()
                        .eq(InviteRecord::getInviteCode, dto.getInviteCode())
                        .eq(InviteRecord::getInviteePhone, dto.getInviteePhone()));
        if (exist != null) {
            return exist;
        }
        InviteRecord record = new InviteRecord();
        record.setInviteCode(inviter.getInviteCode());
        record.setInviterPhone(inviter.getPhone());
        record.setInviteePhone(dto.getInviteePhone());
        record.setPreRegisterAt(OffsetDateTime.now());
        record.setAppRegistered(false);
        record.setMatched(false);
        record.setStatus(0);
        inviteRecordMapper.insert(record);
        return record;
    }

    /**
     * 获取邀请中心完整数据
     */
    public InviterCenterVO getCenter(String phone) {
        Inviter inviter = inviterMapper.selectOne(
                new LambdaQueryWrapper<Inviter>().eq(Inviter::getPhone, phone));
        if (inviter == null) {
            throw new BizException("邀请人不存在");
        }

        // 本周（周一00:00起）
        LocalDate weekStart = LocalDate.now().with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        OffsetDateTime weekStartTs = weekStart.atStartOfDay().atOffset(ZoneOffset.UTC);

        // 本周已匹配数量和金额
        List<InviteRecord> weekRecords = inviteRecordMapper.selectList(
                new LambdaQueryWrapper<InviteRecord>()
                        .eq(InviteRecord::getInviterPhone, phone)
                        .eq(InviteRecord::getStatus, 1)  // 已匹配待结算
                        .ge(InviteRecord::getAppRegisterAt, weekStartTs));

        int weekMatched = weekRecords.size();
        BigDecimal weekReward = weekRecords.stream()
                .map(r -> r.getRewardAmount() != null ? r.getRewardAmount() : rewardPerPerson)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // 待结算 = 状态 1 的所有匹配记录（不限本周）
        List<InviteRecord> pendingList = inviteRecordMapper.selectList(
                new LambdaQueryWrapper<InviteRecord>()
                        .eq(InviteRecord::getInviterPhone, phone)
                        .eq(InviteRecord::getStatus, 1));
        BigDecimal pending = pendingList.stream()
                .map(r -> r.getRewardAmount() != null ? r.getRewardAmount() : rewardPerPerson)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // 距离下一个周日（结算日）的天数
        LocalDate nextSunday = LocalDate.now().with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY));
        int daysToSettlement = (int) java.time.temporal.ChronoUnit.DAYS.between(LocalDate.now(), nextSunday);

        InviterCenterVO vo = new InviterCenterVO();
        inviter.setRewardPerPerson(rewardPerPerson);
        vo.setInviter(inviter);
        vo.setCurrentWeekMatched(weekMatched);
        vo.setCurrentWeekReward(weekReward);
        vo.setPendingReward(pending);
        vo.setDaysToSettlement(daysToSettlement);
        vo.setRewardPerPerson(rewardPerPerson);
        vo.setInviteLink(inviteBaseUrl + "/r/" + inviter.getInviteCode());
        return vo;
    }

    /**
     * 获取邀请历史明细
     */
    public List<InviteRecordVO> listInviteRecords(String phone) {
        List<InviteRecord> records = inviteRecordMapper.selectList(
                new LambdaQueryWrapper<InviteRecord>()
                        .eq(InviteRecord::getInviterPhone, phone)
                        .orderByDesc(InviteRecord::getCreatedAt));
        return records.stream().map(r -> {
            InviteRecordVO vo = new InviteRecordVO();
            BeanUtils.copyProperties(r, vo);
            return vo;
        }).collect(Collectors.toList());
    }
}
