package com.yuntu.invite.controller;

import com.yuntu.invite.common.R;
import com.yuntu.invite.dto.InviterLoginDTO;
import com.yuntu.invite.dto.PreRegisterDTO;
import com.yuntu.invite.entity.Inviter;
import com.yuntu.invite.entity.InviteRecord;
import com.yuntu.invite.service.InviterService;
import com.yuntu.invite.vo.InviterCenterVO;
import com.yuntu.invite.vo.InviteRecordVO;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 邀请人端接口（手机号即身份，无需验证码）
 */
@RestController
@RequestMapping("/inviter")
public class InviterController {

    @Autowired
    private InviterService inviterService;

    /** 手机号进入/自动注册 */
    @PostMapping("/login")
    public R<Inviter> login(@Valid @RequestBody InviterLoginDTO dto) {
        return R.ok(inviterService.loginOrCreate(dto));
    }

    /** 邀请中心数据 */
    @GetMapping("/center")
    public R<InviterCenterVO> center(@RequestParam String phone) {
        return R.ok(inviterService.getCenter(phone));
    }

    /** 历史明细 */
    @GetMapping("/records")
    public R<List<InviteRecordVO>> records(@RequestParam String phone) {
        return R.ok(inviterService.listInviteRecords(phone));
    }
}
