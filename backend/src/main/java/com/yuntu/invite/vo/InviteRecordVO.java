package com.yuntu.invite.vo;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class InviteRecordVO {

    private Long id;
    private String inviteePhone;
    private LocalDateTime preRegisterAt;
    private Boolean appRegistered;
    private LocalDateTime appRegisterAt;
    private Boolean matched;
    private BigDecimal rewardAmount;
    /** 0-待匹配 1-已匹配 2-已结算 3-已过期 */
    private Integer status;
    private String statusText;

    public String getStatusText() {
        if (status == null) return "";
        switch (status) {
            case 0: return "等待在APP注册";
            case 1: return "已匹配·待结算";
            case 2: return "已结算";
            case 3: return "已过期";
            default: return "未知";
        }
    }
}
