package com.yuntu.invite.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("invite.app_user_mirror")
public class AppUserMirror {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String phone;

    private String appUserId;

    private LocalDateTime registeredAt;

    private LocalDateTime syncedAt;
}
