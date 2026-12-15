package com.yuntu.invite.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yuntu.invite.entity.AppUserMirror;
import com.yuntu.invite.mapper.AppUserMirrorMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;

/**
 * APP用户镜像同步 Service
 * 云途APP注册成功时，主动调用此接口同步手机号 → 拉新系统据此完成"匹配"
 * 这是独立于APP的拉新系统获取注册成功事件的唯一渠道
 */
@Slf4j
@Service
public class AppUserMirrorService {

    @Autowired
    private AppUserMirrorMapper mirrorMapper;

    /**
     * APP注册回调 / 批量同步
     */
    @Transactional
    public void syncRegisteredUser(String phone, String appUserId, OffsetDateTime registeredAt) {
        AppUserMirror exist = mirrorMapper.selectOne(
                new LambdaQueryWrapper<AppUserMirror>().eq(AppUserMirror::getPhone, phone));
        if (exist == null) {
            AppUserMirror m = new AppUserMirror();
            m.setPhone(phone);
            m.setAppUserId(appUserId);
            m.setRegisteredAt(registeredAt != null ? registeredAt : OffsetDateTime.now());
            m.setSyncedAt(OffsetDateTime.now());
            mirrorMapper.insert(m);
            log.info("APP用户镜像新增：phone={}", phone);
        } else {
            boolean needUpdate = false;
            if (appUserId != null && !appUserId.equals(exist.getAppUserId())) {
                exist.setAppUserId(appUserId);
                needUpdate = true;
            }
            if (registeredAt != null && exist.getRegisteredAt() == null) {
                exist.setRegisteredAt(registeredAt);
                needUpdate = true;
            }
            exist.setSyncedAt(OffsetDateTime.now());
            if (needUpdate) mirrorMapper.updateById(exist);
        }
    }

    /**
     * 批量同步
     */
    @Transactional
    public int batchSync(List<AppUserMirror> mirrors) {
        int count = 0;
        for (AppUserMirror m : mirrors) {
            syncRegisteredUser(m.getPhone(), m.getAppUserId(), m.getRegisteredAt());
            count++;
        }
        return count;
    }
}
