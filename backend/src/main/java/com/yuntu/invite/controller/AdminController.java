package com.yuntu.invite.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.yuntu.invite.common.BizException;
import com.yuntu.invite.common.R;
import com.yuntu.invite.dto.AdminLoginDTO;
import com.yuntu.invite.entity.*;
import com.yuntu.invite.mapper.*;
import com.yuntu.invite.service.AdminService;
import com.yuntu.invite.service.SettlementService;
import com.yuntu.invite.vo.DashboardVO;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.TemporalAdjusters;
import java.util.List;
import java.util.Map;

/**
 * 后台管理端接口
 */
@RestController
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private AdminService adminService;

    @Autowired
    private InviterMapper inviterMapper;

    @Autowired
    private InviteRecordMapper inviteRecordMapper;

    @Autowired
    private SettlementMapper settlementMapper;

    @Autowired
    private SettlementDetailMapper detailMapper;

    @Autowired
    private SettlementService settlementService;

    @PostMapping("/auth/login")
    public R<Map<String, Object>> login(@Valid @RequestBody AdminLoginDTO dto) {
        return R.ok(adminService.login(dto));
    }

    @GetMapping("/dashboard")
    public R<DashboardVO> dashboard() {
        DashboardVO vo = new DashboardVO();
        vo.setTotalInvitees(inviteRecordMapper.selectCount(null));
        vo.setTotalMatched(inviteRecordMapper.selectCount(
                new LambdaQueryWrapper<InviteRecord>().eq(InviteRecord::getMatched, true)));

        List<Settlement> settled = settlementMapper.selectList(
                new LambdaQueryWrapper<Settlement>().in(Settlement::getStatus, 1, 2));
        BigDecimal total = settled.stream()
                .map(Settlement::getTotalAmount).reduce(BigDecimal.ZERO, BigDecimal::add);
        vo.setTotalReward(total);

        // 待发放：状态1的结算批次 + 状态1的未结算记录金额
        BigDecimal pendingSettlementAmount = settled.stream()
                .filter(s -> s.getStatus() == 1)
                .map(Settlement::getTotalAmount).reduce(BigDecimal.ZERO, BigDecimal::add);

        vo.setPendingReward(pendingSettlementAmount);

        // 本周
        LocalDate weekStart = LocalDate.now().with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        vo.setWeekMatched(inviteRecordMapper.selectCount(
                new LambdaQueryWrapper<InviteRecord>()
                        .eq(InviteRecord::getMatched, true)
                        .ge(InviteRecord::getUpdatedAt, weekStart.atStartOfDay())));

        // 活跃邀请人
        vo.setActiveInviters(inviteRecordMapper.selectCount(
                new LambdaQueryWrapper<InviteRecord>()
                        .ge(InviteRecord::getCreatedAt, LocalDate.now().minusDays(30).atStartOfDay())));

        return R.ok(vo);
    }

    /** 邀请记录分页（支持条件筛选） */
    @GetMapping("/records")
    public R<Page<InviteRecord>> records(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String inviterPhone,
            @RequestParam(required = false) String inviteePhone,
            @RequestParam(required = false) Integer status) {
        LambdaQueryWrapper<InviteRecord> q = new LambdaQueryWrapper<>();
        if (inviterPhone != null && !inviterPhone.isBlank()) q.like(InviteRecord::getInviterPhone, inviterPhone);
        if (inviteePhone != null && !inviteePhone.isBlank()) q.like(InviteRecord::getInviteePhone, inviteePhone);
        if (status != null) q.eq(InviteRecord::getStatus, status);
        q.orderByDesc(InviteRecord::getCreatedAt);
        return R.ok(inviteRecordMapper.selectPage(Page.of(page, size), q));
    }

    /** 邀请人列表 */
    @GetMapping("/inviters")
    public R<Page<Inviter>> inviters(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String phone) {
        LambdaQueryWrapper<Inviter> q = new LambdaQueryWrapper<>();
        if (phone != null && !phone.isBlank()) q.like(Inviter::getPhone, phone);
        q.orderByDesc(Inviter::getTotalInvites);
        return R.ok(inviterMapper.selectPage(Page.of(page, size), q));
    }

    /** 结算批次列表 */
    @GetMapping("/settlements")
    public R<List<Settlement>> settlements() {
        LambdaQueryWrapper<Settlement> q = new LambdaQueryWrapper<>();
        q.orderByDesc(Settlement::getPeriodEnd);
        return R.ok(settlementMapper.selectList(q));
    }

    /** 批次详情（含明细） */
    @GetMapping("/settlements/{id}")
    public R<Map<String, Object>> settlementDetail(@PathVariable Long id) {
        Settlement s = settlementMapper.selectById(id);
        if (s == null) throw new BizException("批次不存在");
        List<SettlementDetail> details = detailMapper.selectList(
                new LambdaQueryWrapper<SettlementDetail>().eq(SettlementDetail::getSettlementId, id)
                        .orderByDesc(SettlementDetail::getRewardAmount));
        return R.ok(Map.of("settlement", s, "details", details));
    }

    /** 手动触发结算（测试用/补跑） */
    @PostMapping("/settlements/execute")
    public R<Settlement> executeNow() {
        return R.ok(settlementService.executeWeeklySettlement());
    }

    /** 标记批次已发放 */
    @PostMapping("/settlements/{id}/mark-paid")
    public R<Void> markPaid(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String operator = body.getOrDefault("operator", "system");
        settlementService.markPaid(id, operator);
        return R.ok();
    }
}
