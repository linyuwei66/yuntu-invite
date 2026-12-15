package com.yuntu.invite.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Data
@TableName("invite.inviter")
public class Inviter {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String phone;

    private String inviteCode;

    private String nickname;

    private String avatarUrl;

    private Integer totalInvites;

    private BigDecimal totalReward;

    private BigDecimal pendingReward;

    private Integer status;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;

    @TableField(exist = false)
    private BigDecimal rewardPerPerson;
}
