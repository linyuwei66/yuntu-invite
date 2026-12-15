package com.yuntu.invite.controller;

import com.yuntu.invite.common.R;
import com.yuntu.invite.entity.AppUserMirror;
import com.yuntu.invite.service.AppUserMirrorService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Map;

/**
 * 供云途 APP 后端调用的用户注册同步接口
 * （可加签名/IP白名单，MVP 先简化）
 */
@RestController
@RequestMapping("/sync")
public class AppSyncController {

    @Autowired
    private AppUserMirrorService mirrorService;

    /** 单用户注册回调 */
    @PostMapping("/user")
    public R<Void> syncOne(@RequestBody Map<String, Object> body) {
        String phone = (String) body.get("phone");
        String appUserId = (String) body.get("appUserId");
        String registeredAtStr = (String) body.get("registeredAt");
        OffsetDateTime registeredAt = registeredAtStr != null ? OffsetDateTime.parse(registeredAtStr) : null;
        mirrorService.syncRegisteredUser(phone, appUserId, registeredAt);
        return R.ok();
    }

    /** 批量同步（用于首次历史数据迁移） */
    @PostMapping("/users/batch")
    public R<Integer> syncBatch(@RequestBody List<AppUserMirror> list) {
        return R.ok(mirrorService.batchSync(list));
    }
}
