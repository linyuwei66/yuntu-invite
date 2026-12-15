package com.yuntu.invite;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
@EnableAsync
@MapperScan("com.yuntu.invite.mapper")
public class YuntuInviteApplication {
    public static void main(String[] args) {
        SpringApplication.run(YuntuInviteApplication.class, args);
    }
}
