package com.yuntu.invite.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yuntu.invite.common.BizException;
import com.yuntu.invite.entity.Inviter;
import com.yuntu.invite.entity.InviteRecord;
import com.yuntu.invite.entity.Settlement;
import com.yuntu.invite.entity.SettlementDetail;
import com.yuntu.invite.mapper.InviterMapper;
import com.yuntu.invite.mapper.InviteRecordMapper;
import com.yuntu.invite.mapper.SettlementDetailMapper;
import com.yuntu.invite.mapper.SettlementMapper;
import lombok.extern.slf4j.Slf4j;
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
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
public class SettlementService {

    @Autowired
    private SettlementMapper settlementMapper;

    @Autowired
    private SettlementDetailMapper detailMapper;

    @Autowired
    private InviteRecordMapper inviteRecordMapper;

    @Autowired
    private InviterMapper inviterMapper;

    @Value("${invite.reward-per-person}")
    private BigDecimal rewardPerPerson;

    /**
     * 执行周结算
     * 逻辑：取上一个周一 00:00 ~ 本周日 23:59 期间已匹配但未结算的记录，按邀请人聚合，生成结算批次与明细
     */
    @Transactional
    public Settlement executeWeeklySettlement() {
        LocalDate today = LocalDate.now();
        // 本周一
        LocalDate weekStart = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        // 下周一
        LocalDate nextWeekMonday = weekStart.plusWeeks(1);
        // 上一个周一作为结算周期开始
        LocalDate periodStart = weekStart.minusWeeks(1);
        LocalDate periodEnd = weekStart.minusDays(1);

        String batchNo = String.format("%d-W%02d",
                periodStart.getYear(),
                periodStart.get(java.time.temporal.IsoFields.WEEK_OF_WEEK_BASED_YEAR));

        // 幂等：批次已存在则跳过
        Settlement exist = settlementMapper.selectOne(
                new LambdaQueryWrapper<Settlement>().eq(Settlement::getBatchNo, batchNo));
        if (exist != null) {
            log.warn("结算批次已存在，跳过：{}", batchNo);
            return exist;
        }

        // 取本周一0点前已匹配但未结算的记录
        OffsetDateTime weekStartTs = weekStart.atStartOfDay().atOffset(ZoneOffset.UTC);
        List<InviteRecord> records = inviteRecordMapper.selectList(
                new LambdaQueryWrapper<InviteRecord>()
                        .eq(InviteRecord::getStatus, 1)   // 已匹配待结算
                        .le(InviteRecord::getMatched, true)
                        .le(InviteRecord::getUpdatedAt, weekStartTs));

        if (records.isEmpty()) {
            log.info("周期 {} ~ {} 无待结算记录", periodStart, periodEnd);
            Settlement empty = new Settlement();
            empty.setBatchNo(batchNo);
            empty.setPeriodStart(periodStart);
            empty.setPeriodEnd(periodEnd);
            empty.setTotalAmount(BigDecimal.ZERO);
            empty.setTotalPeople(0);
            empty.setTotalRecords(0);
            empty.setStatus(1); // 直接标记待发放
            settlementMapper.insert(empty);
            return empty;
        }

        // 按邀请人聚合
        Map<String, List<InviteRecord>> grouped = records.stream()
                .collect(Collectors.groupingBy(InviteRecord::getInviterPhone));

        BigDecimal totalAmount = BigDecimal.ZERO;
        List<SettlementDetail> details = new ArrayList<>();

        for (Map.Entry<String, List<InviteRecord>> entry : grouped.entrySet()) {
            String phone = entry.getKey();
            List<InviteRecord> recs = entry.getValue();
            BigDecimal amount = rewardPerPerson.multiply(BigDecimal.valueOf(recs.size()));
            totalAmount = totalAmount.add(amount);

            // 查邀请人昵称
            Inviter inviter = inviterMapper.selectOne(
                    new LambdaQueryWrapper<Inviter>().eq(Inviter::getPhone, phone));

            SettlementDetail detail = new SettlementDetail();
            detail.setInviterPhone(phone);
            detail.setInviterNick(inviter != null ? inviter.getNickname() : null);
            detail.setInviteCount(recs.size());
            detail.setRewardAmount(amount);
            detail.setStatus(0);
            details.add(detail);

            // 更新记录状态
            recs.forEach(r -> {
                r.setStatus(2); // 已结算
                inviteRecordMapper.updateById(r);
            });
        }

        Settlement settlement = new Settlement();
        settlement.setBatchNo(batchNo);
        settlement.setPeriodStart(periodStart);
        settlement.setPeriodEnd(periodEnd);
        settlement.setTotalAmount(totalAmount);
        settlement.setTotalPeople(grouped.size());
        settlement.setTotalRecords(records.size());
        settlement.setStatus(1); // 待发放
        settlementMapper.insert(settlement);

        // 保存明细 & 更新邀请人累计数据
        for (SettlementDetail d : details) {
            d.setSettlementId(settlement.getId());
            detailMapper.insert(d);

            Inviter inviter = inviterMapper.selectOne(
                    new LambdaQueryWrapper<Inviter>().eq(Inviter::getPhone, d.getInviterPhone()));
            if (inviter != null) {
                inviter.setTotalInvites((inviter.getTotalInvites() == null ? 0 : inviter.getTotalInvites()) + d.getInviteCount());
                inviter.setTotalReward((inviter.getTotalReward() == null ? BigDecimal.ZERO : inviter.getTotalReward()).add(d.getRewardAmount()));
                inviterMapper.updateById(inviter);
            }
        }

        log.info("结算批次生成：{}，共 {} 人，{} 条记录，金额 {}", batchNo, grouped.size(), records.size(), totalAmount);
        return settlement;
    }

    /**
     * 标记批次为已发放（运营完成线下/线上转账后调用）
     */
    @Transactional
    public void markPaid(Long settlementId, String operator) {
        Settlement s = settlementMapper.selectById(settlementId);
        if (s == null) throw new BizException("批次不存在");
        if (s.getStatus() != 1) throw new BizException("当前状态不可发放");

        s.setStatus(2);
        s.setPaidAt(OffsetDateTime.now());
        s.setOperator(operator);
        settlementMapper.updateById(s);

        // 更新明细状态
        List<SettlementDetail> details = detailMapper.selectList(
                new LambdaQueryWrapper<SettlementDetail>().eq(SettlementDetail::getSettlementId, settlementId));
        OffsetDateTime now = OffsetDateTime.now();
        for (SettlementDetail d : details) {
            d.setStatus(1);
            d.setPaidAt(now);
            detailMapper.updateById(d);
        }
        log.info("结算批次已发放：{}，操作人：{}", s.getBatchNo(), operator);
    }
}
