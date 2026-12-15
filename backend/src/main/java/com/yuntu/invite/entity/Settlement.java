package com.yuntu.invite.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;

@Data
@TableName("invite.settlement")
public class Settlement {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String batchNo;

    private LocalDate periodStart;

    private LocalDate periodEnd;

    private BigDecimal totalAmount;

    private Integer totalPeople;

    private Integer totalRecords;

    /** 0-处理中 1-待发放 2-已发放 3-发放失败 */
    private Integer status;

    private OffsetDateTime paidAt;

    private String operator;

    private String remark;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
