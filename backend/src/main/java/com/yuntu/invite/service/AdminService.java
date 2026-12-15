package com.yuntu.invite.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.yuntu.invite.common.BizException;
import com.yuntu.invite.dto.AdminLoginDTO;
import com.yuntu.invite.entity.AdminUser;
import com.yuntu.invite.mapper.AdminUserMapper;
import com.yuntu.invite.util.JwtUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.util.HashMap;
import java.util.Map;

@Slf4j
@Service
public class AdminService {

    @Autowired
    private AdminUserMapper adminUserMapper;

    @Autowired
    private JwtUtil jwtUtil;

    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public Map<String, Object> login(AdminLoginDTO dto) {
        AdminUser user = adminUserMapper.selectOne(
                new LambdaQueryWrapper<AdminUser>().eq(AdminUser::getUsername, dto.getUsername()));
        if (user == null || user.getStatus() != 1) {
            throw new BizException("账号不存在或已禁用");
        }
        if (!passwordEncoder.matches(dto.getPassword(), user.getPasswordHash())) {
            throw new BizException("密码错误");
        }
        // 更新最后登录时间
        user.setLastLoginAt(OffsetDateTime.now());
        adminUserMapper.updateById(user);

        String token = jwtUtil.generate(user.getId(), user.getUsername());
        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        result.put("userId", user.getId());
        result.put("username", user.getUsername());
        result.put("realName", user.getRealName());
        result.put("role", user.getRole());
        return result;
    }
}
