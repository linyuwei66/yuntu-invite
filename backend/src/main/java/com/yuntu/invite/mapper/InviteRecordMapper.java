package com.yuntu.invite.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yuntu.invite.entity.InviteRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface InviteRecordMapper extends BaseMapper<InviteRecord> {

    /** 匹配 APP 注册成功的预注册记录 (PostgreSQL UPDATE ... RETURNING — 用 @Select 因为 RETURNING 返回结果集) */
    @Select("UPDATE invite.invite_record r " +
            "SET app_registered = TRUE, matched = TRUE, app_register_at = m.registered_at, " +
            "    status = 1, reward_amount = #{rewardAmount} " +
            "FROM invite.app_user_mirror m " +
            "WHERE r.invitee_phone = m.phone " +
            "  AND r.app_registered = FALSE " +
            "  AND r.status = 0 " +
            "  AND m.registered_at IS NOT NULL " +
            "  AND m.registered_at >= r.pre_register_at " +
            "RETURNING r.*")
    List<InviteRecord> matchAndMarkRegistered(@Param("rewardAmount") java.math.BigDecimal rewardAmount);
}
