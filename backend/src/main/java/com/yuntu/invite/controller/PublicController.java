package com.yuntu.invite.controller;

import com.yuntu.invite.common.R;
import com.yuntu.invite.dto.PreRegisterDTO;
import com.yuntu.invite.entity.Inviter;
import com.yuntu.invite.entity.InviteRecord;
import com.yuntu.invite.mapper.InviterMapper;
import com.yuntu.invite.service.InviterService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

/**
 * 公开接口：预注册、邀请码信息查询
 */
@RestController
@RequestMapping("/public")
public class PublicController {

    @Autowired
    private InviterService inviterService;

    @Autowired
    private InviterMapper inviterMapper;

    /** 预注册（新用户在APP下载前提交手机号） */
    @PostMapping("/pre-register")
    public R<InviteRecord> preRegister(@Valid @RequestBody PreRegisterDTO dto) {
        return R.ok(inviterService.preRegister(dto));
    }

    /** 根据邀请码获取邀请人信息（用于前端展示"你将被 XX 邀请"） */
    @GetMapping("/invite-code/{code}")
    public R<Map<String, Object>> getInviteCodeInfo(@PathVariable String code) {
        Inviter inviter = inviterMapper.selectOne(
                new LambdaQueryWrapper<Inviter>().eq(Inviter::getInviteCode, code));
        Map<String, Object> result = new HashMap<>();
        if (inviter == null || inviter.getStatus() != 1) {
            result.put("valid", false);
        } else {
            result.put("valid", true);
            result.put("nickname", inviter.getNickname() != null ? inviter.getNickname() : "云途旅人");
            result.put("avatarUrl", inviter.getAvatarUrl());
        }
        return R.ok(result);
    }
}
