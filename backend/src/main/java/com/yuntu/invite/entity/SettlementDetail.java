package com.yuntu.invite.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Data
@TableName("invite.settlement_detail")
public class SettlementDetail {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long settlementId;

    private String inviterPhone;

    private String inviterNick;

    private Integer inviteCount;

    private BigDecimal rewardAmount;

    /** 0-待发放 1-已发放 */
    private Integer status;

    private OffsetDateTime paidAt;

    private String remark;

    private OffsetDateTime createdAt;
}
