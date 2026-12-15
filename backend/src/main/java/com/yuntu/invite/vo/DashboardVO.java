package com.yuntu.invite.vo;

import lombok.Data;
import java.math.BigDecimal;

@Data
public class DashboardVO {

    /** 累计邀请人数 */
    private Long totalInvitees;
    /** 累计成功人数（匹配APP注册） */
    private Long totalMatched;
    /** 累计激励金 */
    private BigDecimal totalReward;
    /** 待发放激励金 */
    private BigDecimal pendingReward;
    /** 本周新增成功 */
    private Long weekMatched;
    /** 活跃邀请人数 */
    private Long activeInviters;
}
