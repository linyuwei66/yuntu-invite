-- ============================================================
-- 云途拉新系统 数据库初始化脚本 (PostgreSQL)
-- ============================================================

-- 创建 schema
CREATE SCHEMA IF NOT EXISTS invite;
SET search_path TO invite, public;

-- 启用 UUID 扩展
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- --------------------------------------------------
-- 邀请人表：存储邀请人的核心信息与邀请码
-- --------------------------------------------------
DROP TABLE IF EXISTS invite.inviter CASCADE;
CREATE TABLE invite.inviter (
    id              BIGSERIAL PRIMARY KEY,
    phone           VARCHAR(20) NOT NULL UNIQUE,          -- 邀请人手机号（唯一标识）
    invite_code     VARCHAR(16) NOT NULL UNIQUE,           -- 邀请码（随机生成）
    nickname        VARCHAR(64),                            -- 昵称（可选）
    avatar_url      VARCHAR(512),                           -- 头像（可选）
    total_invites   INT NOT NULL DEFAULT 0,                 -- 累计成功邀请人数
    total_reward    NUMERIC(12,2) NOT NULL DEFAULT 0,       -- 累计已发放激励金
    pending_reward  NUMERIC(12,2) NOT NULL DEFAULT 0,       -- 待结算激励金
    status          SMALLINT NOT NULL DEFAULT 1,            -- 1-有效 0-禁用
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_inviter_phone ON invite.inviter(phone);
CREATE INDEX idx_inviter_code ON invite.inviter(invite_code);
COMMENT ON TABLE  invite.inviter                IS '邀请人表';
COMMENT ON COLUMN invite.inviter.phone         IS '邀请人手机号，唯一';
COMMENT ON COLUMN invite.inviter.invite_code   IS '邀请码，用于生成邀请链接';

-- --------------------------------------------------
-- 邀请记录表：预注册时创建，新用户APP注册成功后更新状态
-- --------------------------------------------------
DROP TABLE IF EXISTS invite.invite_record CASCADE;
CREATE TABLE invite.invite_record (
    id              BIGSERIAL PRIMARY KEY,
    invite_code     VARCHAR(16) NOT NULL,                   -- 邀请码（冗余，便于查询）
    inviter_phone   VARCHAR(20) NOT NULL,                   -- 邀请人手机号（冗余）
    invitee_phone   VARCHAR(20) NOT NULL,                   -- 新用户预注册手机号
    pre_register_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),     -- 预注册时间
    app_registered  BOOLEAN NOT NULL DEFAULT FALSE,         -- 是否已在APP内完成注册
    app_register_at TIMESTAMPTZ,                            -- APP内注册时间（系统定时检查后回填）
    matched         BOOLEAN NOT NULL DEFAULT FALSE,         -- 是否已匹配APP用户
    settlement_id   BIGINT,                                 -- 归属结算批次ID
    reward_amount   NUMERIC(12,2),                           -- 本条记录对应的激励金额
    status          SMALLINT NOT NULL DEFAULT 0,            -- 0-待匹配 1-已匹配 2-已结算 3-已过期
    remark          VARCHAR(256),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(invitee_phone, invite_code)                      -- 同一手机号同一邀请码不重复
);
CREATE INDEX idx_ir_inviter ON invite.invite_record(inviter_phone);
CREATE INDEX idx_ir_invitee ON invite.invite_record(invitee_phone);
CREATE INDEX idx_ir_status  ON invite.invite_record(status);
CREATE INDEX idx_ir_settle  ON invite.invite_record(settlement_id);
COMMENT ON TABLE  invite.invite_record IS '邀请记录（预注册→匹配APP→结算的全链路）';

-- --------------------------------------------------
-- 结算批次表：每周生成一条
-- --------------------------------------------------
DROP TABLE IF EXISTS invite.settlement CASCADE;
CREATE TABLE invite.settlement (
    id              BIGSERIAL PRIMARY KEY,
    batch_no        VARCHAR(32) NOT NULL UNIQUE,            -- 批次号，如 2026-W50
    period_start    DATE NOT NULL,                           -- 结算周期起始日（含）
    period_end      DATE NOT NULL,                           -- 结算周期结束日（含）
    total_amount    NUMERIC(14,2) NOT NULL DEFAULT 0,       -- 本批次总激励金
    total_people    INT NOT NULL DEFAULT 0,                  -- 本批次涉及人数
    total_records   INT NOT NULL DEFAULT 0,                  -- 本批次总记录数
    status          SMALLINT NOT NULL DEFAULT 0,             -- 0-处理中 1-待发放 2-已发放 3-发放失败
    paid_at         TIMESTAMPTZ,
    operator        VARCHAR(64),                             -- 发放操作人
    remark          VARCHAR(512),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_settle_status ON invite.settlement(status);
COMMENT ON TABLE invite.settlement IS '结算批次表';

-- --------------------------------------------------
-- 结算明细表：每批次 × 每邀请人 聚合
-- --------------------------------------------------
DROP TABLE IF EXISTS invite.settlement_detail CASCADE;
CREATE TABLE invite.settlement_detail (
    id              BIGSERIAL PRIMARY KEY,
    settlement_id   BIGINT NOT NULL,
    inviter_phone   VARCHAR(20) NOT NULL,
    inviter_nick    VARCHAR(64),
    invite_count    INT NOT NULL DEFAULT 0,                  -- 本次结算包含的成功邀请人数
    reward_amount   NUMERIC(12,2) NOT NULL DEFAULT 0,       -- 本次结算金额
    status          SMALLINT NOT NULL DEFAULT 0,             -- 0-待发放 1-已发放
    paid_at         TIMESTAMPTZ,
    remark          VARCHAR(256),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_sd_settle ON invite.settlement_detail(settlement_id);
CREATE INDEX idx_sd_phone  ON invite.settlement_detail(inviter_phone);
COMMENT ON TABLE invite.settlement_detail IS '结算明细（批次×邀请人聚合）';

-- --------------------------------------------------
-- 管理员表
-- --------------------------------------------------
DROP TABLE IF EXISTS invite.admin_user CASCADE;
CREATE TABLE invite.admin_user (
    id              BIGSERIAL PRIMARY KEY,
    username        VARCHAR(32) NOT NULL UNIQUE,
    password_hash   VARCHAR(128) NOT NULL,
    real_name       VARCHAR(64),
    role            VARCHAR(16) NOT NULL DEFAULT 'admin',   -- admin / operator
    last_login_at   TIMESTAMPTZ,
    status          SMALLINT NOT NULL DEFAULT 1,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
-- 默认管理员 admin / admin123 （实际使用 BCrypt 加密）
INSERT INTO invite.admin_user(username, password_hash, real_name)
VALUES ('admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '超级管理员');
COMMENT ON TABLE invite.admin_user IS '后台管理员账号';

-- --------------------------------------------------
-- APP用户镜像表：用于系统拉新系统独立匹配APP注册
-- 运维/APP端定期通过此表同步APP注册手机号
-- --------------------------------------------------
DROP TABLE IF EXISTS invite.app_user_mirror CASCADE;
CREATE TABLE invite.app_user_mirror (
    id              BIGSERIAL PRIMARY KEY,
    phone           VARCHAR(20) NOT NULL UNIQUE,
    app_user_id     VARCHAR(64),                             -- APP内部用户ID
    registered_at   TIMESTAMPTZ,                             -- APP注册时间
    synced_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_aum_phone ON invite.app_user_mirror(phone);
COMMENT ON TABLE invite.app_user_mirror IS 'APP用户手机号镜像（用于独立于APP的拉新匹配）';

-- --------------------------------------------------
-- 为每个新手机号自动生成邀请码的函数 & 触发器
-- --------------------------------------------------
CREATE OR REPLACE FUNCTION invite.generate_invite_code() RETURNS TRIGGER AS $$
DECLARE
    code VARCHAR(16);
BEGIN
    -- 生成 8 位大写字母+数字邀请码，循环直到唯一
    LOOP
        code := UPPER(SUBSTRING(MD5(RANDOM()::TEXT || NOW()::TEXT) FROM 1 FOR 8));
        IF NOT EXISTS (SELECT 1 FROM invite.inviter WHERE invite_code = code) THEN
            NEW.invite_code := code;
            EXIT;
        END IF;
    END LOOP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_inviter_gen_code
    BEFORE INSERT ON invite.inviter
    FOR EACH ROW
    WHEN (NEW.invite_code IS NULL)
    EXECUTE FUNCTION invite.generate_invite_code();

-- 自动更新 updated_at
CREATE OR REPLACE FUNCTION invite.touch_updated_at() RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_inviter_touch   BEFORE UPDATE ON invite.inviter         FOR EACH ROW EXECUTE FUNCTION invite.touch_updated_at();
CREATE TRIGGER trg_ir_touch        BEFORE UPDATE ON invite.invite_record   FOR EACH ROW EXECUTE FUNCTION invite.touch_updated_at();
CREATE TRIGGER trg_settle_touch    BEFORE UPDATE ON invite.settlement      FOR EACH ROW EXECUTE FUNCTION invite.touch_updated_at();
CREATE TRIGGER trg_sd_touch        BEFORE UPDATE ON invite.settlement_detail FOR EACH ROW EXECUTE FUNCTION invite.touch_updated_at();

-- 初始数据（可选：给测试手机号生成邀请人记录）
INSERT INTO invite.inviter(phone, nickname) VALUES
    ('13800000001', '云途大使·小王'),
    ('13800000002', '旅行达人·阿May'),
    ('13800000003', '资深签证师·老李');
