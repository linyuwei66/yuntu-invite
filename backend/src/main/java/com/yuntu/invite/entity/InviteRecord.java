package com.yuntu.invite.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Data
@TableName("invite.invite_record")
public class InviteRecord {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String inviteCode;

    private String inviterPhone;

    private String inviteePhone;

    private OffsetDateTime preRegisterAt;

    private Boolean appRegistered;

    private OffsetDateTime appRegisterAt;

    private Boolean matched;

    private Long settlementId;

    private BigDecimal rewardAmount;

    /** 0-待匹配 1-已匹配 2-已结算 3-已过期 */
    private Integer status;

    private String remark;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
