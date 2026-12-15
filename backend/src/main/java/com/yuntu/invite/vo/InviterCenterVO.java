package com.yuntu.invite.vo;

import com.yuntu.invite.entity.Inviter;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class InviterCenterVO {

    /** 邀请人信息 */
    private Inviter inviter;

    /** 本轮（本周）已匹配人数 */
    private Integer currentWeekMatched;

    /** 本轮已匹配激励金 */
    private BigDecimal currentWeekReward;

    /** 待结算激励金（= currentWeekReward + 之前周期未结算） */
    private BigDecimal pendingReward;

    /** 距离下一个结算日还剩多少天 */
    private Integer daysToSettlement;

    /** 人均激励 */
    private BigDecimal rewardPerPerson;

    /** 总邀请链接 */
    private String inviteLink;
}
