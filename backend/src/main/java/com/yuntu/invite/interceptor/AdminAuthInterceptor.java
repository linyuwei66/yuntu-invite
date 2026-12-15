package com.yuntu.invite.interceptor;

import com.yuntu.invite.common.BizException;
import com.yuntu.invite.util.JwtUtil;
import io.jsonwebtoken.Claims;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

@Slf4j
@Component
public class AdminAuthInterceptor implements HandlerInterceptor {

    @Autowired
    private JwtUtil jwtUtil;

    public static final String ATTR_USER_ID = "adminUserId";
    public static final String ATTR_USERNAME = "adminUsername";

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        // CORS 预检请求直接放过
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) return true;

        String token = request.getHeader("Authorization");
        if (token != null && token.startsWith("Bearer ")) {
            token = token.substring(7);
        }
        if (token == null || token.isBlank()) {
            throw new BizException(401, "请先登录");
        }
        Claims claims = jwtUtil.parse(token);
        if (claims == null) {
            throw new BizException(401, "登录已过期");
        }
        request.setAttribute(ATTR_USER_ID, Long.parseLong(claims.getSubject()));
        request.setAttribute(ATTR_USERNAME, claims.get("username"));
        return true;
    }
}
