package com.fenglin.springboottest.init;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Map;

/**
 * 启动即自建库与表（无需手动执行 SQL / 无需 mysql 客户端）。
 * - 连接到「无库」地址，执行 CREATE DATABASE IF NOT EXISTS aurora
 * - 在 aurora 下 CREATE TABLE IF NOT EXISTS app_user
 *
 * 注册自 2026-10 起不再收集邮箱：email 列允许 NULL（历史账号仍带值）。
 * 图形验证码存内存（CaptchaService），无需建表；旧的 email_code 表不再创建
 * （对已存在的旧库，可在 MySQL 里手动 DROP TABLE IF EXISTS aurora.email_code）。
 *
 * 注意：JDBC 的 Statement.execute() 默认只执行单条 SQL，不能把多条以分号拼接的
 * DDL 一次性发给 MySQL（会报语法错误）。因此这里逐条 execute，每条独立、幂等安全。
 */
@Component
public class SchemaInitializer implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(SchemaInitializer.class);

    @Value("${auth.db.admin-url}")
    private String adminUrl;
    @Value("${spring.datasource.username}")
    private String username;
    @Value("${spring.datasource.password}")
    private String password;

    /** 后台管理账号：登录后台管理系统用（见 AdminController） */
    @Value("${admin.username:admin}")
    private String adminUsername;
    /** 后台管理默认密码（BCrypt 哈希后入库，仅创建/明文重置时使用） */
    @Value("${admin.default-password}")
    private String adminDefaultPassword;

    private static final String CREATE_DB =
            "CREATE DATABASE IF NOT EXISTS aurora CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci";

    private static final String CREATE_APP_USER = """
            CREATE TABLE IF NOT EXISTS aurora.app_user (
              id BIGINT NOT NULL AUTO_INCREMENT,
              username VARCHAR(20) NOT NULL,
              email VARCHAR(120) NULL,
              nickname VARCHAR(24),
              birthday DATE NULL,
              tags VARCHAR(200) NULL,
              avatar VARCHAR(300) NULL,
              password VARCHAR(100) NOT NULL,
              role TINYINT NOT NULL DEFAULT 1,
              created_at DATETIME,
              updated_at DATETIME,
              PRIMARY KEY (id),
              UNIQUE KEY uk_username (username),
              UNIQUE KEY uk_email (email)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /** 兼容旧库：email 原为 NOT NULL，改为可空（幂等，每次启动执行也不影响数据） */
    private static final String ALTER_EMAIL_NULL =
            "ALTER TABLE aurora.app_user MODIFY email VARCHAR(120) NULL";

    /** 兼容旧库：补权限列 role（0=管理员，1=默认）；列已存在时 execLenient 会忽略 1060 */
    private static final String ALTER_APP_USER_ROLE =
            "ALTER TABLE aurora.app_user ADD COLUMN role TINYINT NOT NULL DEFAULT 1";

    /** 兼容旧库：补「我的资料」持久化列（生日 / 个性标签）；列已存在时忽略 1060 */
    private static final String ALTER_APP_USER_BIRTHDAY =
            "ALTER TABLE aurora.app_user ADD COLUMN birthday DATE NULL";
    private static final String ALTER_APP_USER_TAGS =
            "ALTER TABLE aurora.app_user ADD COLUMN tags VARCHAR(200) NULL";

    /** 兼容旧库：补头像列（preset:xxx 或 /uploads/avatars/xxx.png）；列已存在时忽略 1060 */
    private static final String ALTER_APP_USER_AVATAR =
            "ALTER TABLE aurora.app_user ADD COLUMN avatar VARCHAR(300) NULL";

    /* ---------------- 「发现」帖子模块（pet_post 系列） ---------------- */

    private static final String CREATE_PET_POST = """
            CREATE TABLE IF NOT EXISTS aurora.pet_post (
              id BIGINT NOT NULL AUTO_INCREMENT,
              title VARCHAR(80),
              content TEXT,
              category VARCHAR(20) NOT NULL DEFAULT 'cat',
              tags VARCHAR(200),
              author VARCHAR(20) NOT NULL,
              author_name VARCHAR(24),
              created_at DATETIME,
              PRIMARY KEY (id),
              KEY idx_category (category),
              KEY idx_created (created_at)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    private static final String CREATE_PET_POST_MEDIA = """
            CREATE TABLE IF NOT EXISTS aurora.pet_post_media (
              id BIGINT NOT NULL AUTO_INCREMENT,
              post_id BIGINT NOT NULL,
              media_type VARCHAR(10) NOT NULL,
              url VARCHAR(300) NOT NULL,
              name VARCHAR(200),
              size_bytes BIGINT,
              sort_no INT,
              PRIMARY KEY (id),
              KEY idx_post (post_id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    private static final String CREATE_PET_POST_LIKE = """
            CREATE TABLE IF NOT EXISTS aurora.pet_post_like (
              id BIGINT NOT NULL AUTO_INCREMENT,
              post_id BIGINT NOT NULL,
              user_key VARCHAR(20) NOT NULL,
              created_at DATETIME,
              PRIMARY KEY (id),
              UNIQUE KEY uk_post_user (post_id, user_key)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    private static final String CREATE_PET_POST_COMMENT = """
            CREATE TABLE IF NOT EXISTS aurora.pet_post_comment (
              id BIGINT NOT NULL AUTO_INCREMENT,
              post_id BIGINT NOT NULL,
              author VARCHAR(20) NOT NULL,
              author_name VARCHAR(24),
              content VARCHAR(300) NOT NULL,
              reply_to_id BIGINT NULL,
              reply_to_author VARCHAR(20) NULL,
              created_at DATETIME,
              PRIMARY KEY (id),
              KEY idx_post (post_id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /** 兼容旧库：评论表补「回复目标」两列（楼中楼）；列已存在时 execLenient 忽略 1060 */
    private static final String ALTER_COMMENT_REPLY_TO_ID =
            "ALTER TABLE aurora.pet_post_comment ADD COLUMN reply_to_id BIGINT NULL";
    private static final String ALTER_COMMENT_REPLY_TO_AUTHOR =
            "ALTER TABLE aurora.pet_post_comment ADD COLUMN reply_to_author VARCHAR(20) NULL";

    /* ---------------- 帖子收藏 / 举报 ---------------- */

    private static final String CREATE_PET_POST_FAVORITE = """
            CREATE TABLE IF NOT EXISTS aurora.pet_post_favorite (
              id BIGINT NOT NULL AUTO_INCREMENT,
              post_id BIGINT NOT NULL,
              user_key VARCHAR(20) NOT NULL,
              created_at DATETIME,
              PRIMARY KEY (id),
              UNIQUE KEY uk_post_user (post_id, user_key),
              KEY idx_user (user_key)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    private static final String CREATE_PET_POST_REPORT = """
            CREATE TABLE IF NOT EXISTS aurora.pet_post_report (
              id BIGINT NOT NULL AUTO_INCREMENT,
              post_id BIGINT NOT NULL,
              reporter VARCHAR(20) NOT NULL,
              reason VARCHAR(200) NOT NULL,
              status VARCHAR(16) NOT NULL DEFAULT 'pending',
              created_at DATETIME,
              handled_at DATETIME NULL,
              PRIMARY KEY (id),
              KEY idx_status (status),
              UNIQUE KEY uk_post_reporter (post_id, reporter)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /* ---------------- 关注 / 粉丝（pet_follow） ---------------- */

    private static final String CREATE_PET_FOLLOW = """
            CREATE TABLE IF NOT EXISTS aurora.pet_follow (
              id BIGINT NOT NULL AUTO_INCREMENT,
              follower_key VARCHAR(20) NOT NULL,
              followee_key VARCHAR(20) NOT NULL,
              created_at DATETIME,
              PRIMARY KEY (id),
              UNIQUE KEY uk_follower_followee (follower_key, followee_key),
              KEY idx_followee (followee_key),
              KEY idx_follower (follower_key)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /* ---------------- 好友关系 / 私信（pet_friend / pet_message） ---------------- */

    /**
     * 好友关系表。
     * 成为好友时写双向两条记录（A→B、B→A），各自的好友列表只需按 owner_key 查一次；
     * 申请阶段只写一条（申请人 → 对方，status=pending）。
     */
    private static final String CREATE_PET_FRIEND = """
            CREATE TABLE IF NOT EXISTS aurora.pet_friend (
              id BIGINT NOT NULL AUTO_INCREMENT,
              owner_key VARCHAR(20) NOT NULL,
              friend_key VARCHAR(20) NOT NULL,
              friend_name VARCHAR(24),
              status VARCHAR(16) NOT NULL DEFAULT 'pending',
              source VARCHAR(16) DEFAULT 'manual',
              created_at DATETIME,
              accepted_at DATETIME,
              PRIMARY KEY (id),
              UNIQUE KEY uk_owner_friend (owner_key, friend_key),
              KEY idx_owner_status (owner_key, status)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /**
     * 好友私信表。每条是一句话，按 (owner_key, peer_key) 聚合为会话。
     * 发送时写两条：自己一侧（read=1）+ 对方一侧（read=0，用于未读统计）。
     */
    private static final String CREATE_PET_MESSAGE = """
            CREATE TABLE IF NOT EXISTS aurora.pet_message (
              id BIGINT NOT NULL AUTO_INCREMENT,
              owner_key VARCHAR(20) NOT NULL,
              peer_key VARCHAR(20) NOT NULL,
              peer_name VARCHAR(24),
              from_key VARCHAR(20) NOT NULL,
              from_name VARCHAR(24),
              content VARCHAR(500) NOT NULL,
              read_flag TINYINT(1) NOT NULL DEFAULT 1,
              created_at DATETIME,
              PRIMARY KEY (id),
              KEY idx_owner_peer (owner_key, peer_key),
              KEY idx_owner_created (owner_key, created_at)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /**
     * 知识课堂文章表。tags / content 存 JSON 字符串：
     *   tags    -> ["疫苗","健康"]
     *   content -> [{"h":"小节标题","p":"小节正文"}]
     * 浏览数 views 在打开详情时 +1（KnowledgeServiceImpl.read）。
     */
    private static final String CREATE_PET_KNOWLEDGE = """
            CREATE TABLE IF NOT EXISTS aurora.pet_knowledge (
              id BIGINT NOT NULL AUTO_INCREMENT,
              cat VARCHAR(20) NOT NULL DEFAULT 'all',
              title VARCHAR(80) NOT NULL,
              summary VARCHAR(300),
              tags TEXT NULL,
              content MEDIUMTEXT NULL,
              views BIGINT NOT NULL DEFAULT 0,
              created_at DATETIME,
              updated_at DATETIME,
              PRIMARY KEY (id),
              KEY idx_cat (cat)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /* ---------------- 萌宠分类 / 品种图鉴（pet_category 系列） ---------------- */

    private static final String CREATE_PET_CATEGORY = """
            CREATE TABLE IF NOT EXISTS aurora.pet_category (
              id VARCHAR(20) NOT NULL,
              name VARCHAR(40) NOT NULL,
              icon VARCHAR(10),
              color VARCHAR(20),
              image VARCHAR(300),
              sort_no INT NOT NULL DEFAULT 0,
              PRIMARY KEY (id),
              KEY idx_sort (sort_no)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    private static final String CREATE_PET_BREED = """
            CREATE TABLE IF NOT EXISTS aurora.pet_breed (
              id BIGINT NOT NULL AUTO_INCREMENT,
              category_id VARCHAR(20) NOT NULL,
              name VARCHAR(40) NOT NULL,
              image VARCHAR(300),
              description VARCHAR(200),
              sort_no INT NOT NULL DEFAULT 0,
              temperament VARCHAR(100),
              care_level VARCHAR(20),
              suitable_for VARCHAR(100),
              PRIMARY KEY (id),
              KEY idx_category_sort (category_id, sort_no)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """;

    /* 老库补列（幂等：列已存在时忽略 MySQL 1060 错误，见 execLenient） */
    private static final String ALTER_BREED_TEMPERAMENT =
            "ALTER TABLE aurora.pet_breed ADD COLUMN temperament VARCHAR(100) NULL";
    private static final String ALTER_BREED_CARE_LEVEL =
            "ALTER TABLE aurora.pet_breed ADD COLUMN care_level VARCHAR(20) NULL";
    private static final String ALTER_BREED_SUITABLE_FOR =
            "ALTER TABLE aurora.pet_breed ADD COLUMN suitable_for VARCHAR(100) NULL";

    /**
     * 分类种子数据：幂等写入（已存在则更新名称/图标/颜色/排序，不覆盖用户后续改动之外的结构）。
     * 与前端 petData.js 的 8 大类保持一致。
     */
    private static final String SEED_PET_CATEGORY = """
            INSERT INTO aurora.pet_category (id, name, icon, color, image, sort_no) VALUES
              ('cat',   '猫类', '喵', '#ff6fa8', '/images/pets/cat.png',     1),
              ('dog',   '狗类', '汪', '#ff8a5c', '/images/pets/dog.png',     2),
              ('small', '小宠', '啮', '#8b7bff', '/images/pets/hamster.png', 3),
              ('bird',  '鸟类', '啾', '#3ec4a8', '/images/pets/bird.png',    4),
              ('fish',  '水族', '鱼', '#4ab3e8', '/images/pets/fish.png',    5),
              ('reptile','爬宠', '爬', '#2eb872', '/images/pets/reptile.png', 6),
              ('exotic', '异宠', '奇', '#b06ad6', '/images/pets/exotic.png',  7),
              ('farm',   '农场萌宠', '牧', '#e8a33d', '/images/pets/farm.png', 8)
            ON DUPLICATE KEY UPDATE
              name = VALUES(name), icon = VALUES(icon), color = VALUES(color),
              image = VALUES(image), sort_no = VALUES(sort_no)
            """;

    /**
     * 品种种子数据：仅当表为空时写入，避免每次启动清空表（用户可能已自行增删品种）。
     * 需要重置为初始 48 个品种时，执行 db/pet_category.sql 即可。
     */
    private static final String COUNT_PET_BREED = "SELECT COUNT(*) FROM aurora.pet_breed";

    private static final String SEED_PET_BREED = """
            INSERT INTO aurora.pet_breed (category_id, name, image, description, sort_no) VALUES
              ('cat', '布偶猫',     '/images/pets/cat.png',          '温顺黏人，蓝眼睛像小天使', 1),
              ('cat', '英国短毛猫', '/images/pets/cat_british.png',  '圆脸胖墩，慵懒小可爱',     2),
              ('cat', '缅因猫',     '/images/pets/cat_maine.png',    '体型巨大，温柔的毛毛怪',   3),
              ('cat', '橘猫',       '/images/pets/cat_orange.png',   '十橘九胖，干饭第一名',     4),
              ('cat', '暹罗猫',     '/images/pets/cat_siamese.png',  '话痨小煤球，超爱撒娇',     5),
              ('cat', '三花猫',     '/images/pets/cat_calico.png',   '三色小仙女，温柔又亲人',   6),
              ('dog', '柯基',       '/images/pets/dog.png',          '蜜桃臀小短腿，快乐源泉',   1),
              ('dog', '金毛',       '/images/pets/dog_golden.png',   '暖男代表，温柔大暖炉',     2),
              ('dog', '柴犬',       '/images/pets/dog_shiba.png',    '表情包担当，倔强又可爱',   3),
              ('dog', '哈士奇',     '/images/pets/dog_husky.png',    '行走的拆迁队，二哈本哈',   4),
              ('dog', '边牧',       '/images/pets/dog_border.png',   '狗界智商天花板，运动健将', 5),
              ('dog', '泰迪',       '/images/pets/dog_poodle.png',   '卷毛小玩偶，机灵又粘人',   6),
              ('small', '仓鼠',     '/images/pets/hamster.png',         '腮帮子仓库，囤粮小能手', 1),
              ('small', '龙猫',     '/images/pets/small_chinchilla.png','软糯棉花糖，怕热小公主', 2),
              ('small', '兔子',     '/images/pets/small_rabbit.png',    '长耳吃货，安静又软萌',   3),
              ('small', '荷兰猪',   '/images/pets/small_guinea.png',    '咕咕叫的小胖墩，超亲人', 4),
              ('small', '蜜袋鼯',   '/images/pets/small_sugar_glider.png','会飞的小糖果，夜里撒娇', 5),
              ('small', '沙鼠',     '/images/pets/small_gerbil.png',    '捧着瓜子的小圆球，爱囤粮', 6),
              ('bird', '鹦鹉',      '/images/pets/bird.png',            '模仿达人，话痨小歌手',   1),
              ('bird', '文鸟',      '/images/pets/bird_bunting.png',    '圆滚滚小白团，安静温顺', 2),
              ('bird', '玄凤',      '/images/pets/bird_cockatiel.png',  '黄冠腮红，吹口哨高手',   3),
              ('bird', '鸽子',      '/images/pets/bird_pigeon.png',     '和平使者，咕咕小邮差',   4),
              ('bird', '虎皮鹦鹉',  '/images/pets/bird_budgie.png',     '斑纹小歌手，学舌小天才', 5),
              ('bird', '牡丹鹦鹉',  '/images/pets/bird_lovebird.png',   '粉色小情侣，甜到犯规',   6),
              ('fish', '金鱼',      '/images/pets/fish.png',            '圆肚小福星，慢悠悠摆尾', 1),
              ('fish', '锦鲤',      '/images/pets/fish_koi.png',        '好运象征，池中花团锦簇', 2),
              ('fish', '斗鱼',      '/images/pets/fish_betta.png',      '飘逸长鳍，孤傲小武士',   3),
              ('fish', '热带鱼',    '/images/pets/fish_tropical.png',   '色彩斑斓，群游小精灵',   4),
              ('fish', '孔雀鱼',    '/images/pets/fish_guppy.png',      '拖着彩虹裙摆，水中舞娘', 5),
              ('fish', '小丑鱼',    '/images/pets/fish_clownfish.png',  '橙白小丑服，海葵里捉迷藏', 6),
              ('reptile', '乌龟',   '/images/pets/reptile_turtle.png',  '慢悠悠的小寿星，背壳藏着小宇宙', 1),
              ('reptile', '蜥蜴',   '/images/pets/reptile_lizard.png',  '攀爬小能手，鳞片闪着微光',   2),
              ('reptile', '守宫',   '/images/pets/reptile_gecko.png',   '豹纹小可爱，夜里睁着大眼睛', 3),
              ('reptile', '陆龟',   '/images/pets/reptile_tortoise.png','背着小房子的慢悠悠旅行家', 4),
              ('reptile', '变色龙', '/images/pets/reptile_chameleon.png','伪装大师，情绪写在身上',   5),
              ('reptile', '玉米蛇', '/images/pets/reptile_cornsnake.png','橙白小玉米，温顺不吓人',   6),
              ('exotic', '刺猬',    '/images/pets/exotic_hedgehog.png', '软刺小团子，捧着苹果撒娇', 1),
              ('exotic', '狐狸',    '/images/pets/exotic_fox.png',      '蓬松大尾巴，机灵又黏人',   2),
              ('exotic', '浣熊',    '/images/pets/exotic_raccoon.png',  '黑眼罩小淘气，洗东西爱好者', 3),
              ('exotic', '耳廓狐',  '/images/pets/exotic_fennec.png',   '大耳朵小雷达，沙漠萌主',   4),
              ('exotic', '水獭',    '/images/pets/exotic_otter.png',    '抱着贝壳仰泳，撒娇高手',   5),
              ('exotic', '雪貂',    '/images/pets/exotic_ferret.png',   '细长小懒虫，蜷成团秒睡',   6),
              ('farm', '小羊',      '/images/pets/farm_sheep.png',      '卷卷羊毛云朵，咩咩叫的小甜心', 1),
              ('farm', '小猪',      '/images/pets/farm_pig.png',        '圆滚滚小粉团，卷尾巴小懒虫', 2),
              ('farm', '小鸭',      '/images/pets/farm_duck.png',       '黄茸茸小水手，摇摇摆摆跟着走', 3),
              ('farm', '小牛',      '/images/pets/farm_calf.png',       '黑白花小奶球，叼着三叶草',   4),
              ('farm', '小马',      '/images/pets/farm_pony.png',       '蓬松小鬃毛，哒哒哒跑圈圈',   5),
              ('farm', '小鹅',      '/images/pets/farm_gosling.png',    '毛茸茸小管家，嘎嘎嘎巡逻',   6)
            """;

    @Override
    public void run(String... args) {
        try (Connection conn = DriverManager.getConnection(adminUrl, username, password);
             Statement st = conn.createStatement()) {
            st.execute(CREATE_DB);
            log.info("数据库 aurora 已就绪（若不存在则已创建）");
            st.execute(CREATE_APP_USER);
            st.execute(ALTER_EMAIL_NULL);
            execLenient(st, ALTER_APP_USER_ROLE);
            execLenient(st, ALTER_APP_USER_BIRTHDAY);
            execLenient(st, ALTER_APP_USER_TAGS);
            execLenient(st, ALTER_APP_USER_AVATAR);
            log.info("数据表 aurora.app_user 已就绪（含权限列 role: 0=管理员, 1=默认；资料列 birthday/tags/avatar）");
            seedAdminIfAbsent(st);
            upgradePlaintextPasswords(st);
            st.execute(CREATE_PET_POST);
            st.execute(CREATE_PET_POST_MEDIA);
            st.execute(CREATE_PET_POST_LIKE);
            st.execute(CREATE_PET_POST_COMMENT);
            execLenient(st, ALTER_COMMENT_REPLY_TO_ID);
            execLenient(st, ALTER_COMMENT_REPLY_TO_AUTHOR);
            st.execute(CREATE_PET_POST_FAVORITE);
            st.execute(CREATE_PET_POST_REPORT);
            st.execute(CREATE_PET_FOLLOW);
            log.info("数据表 aurora.pet_post / media / like / comment(含楼中楼) / favorite / report / follow 已就绪");
            st.execute(CREATE_PET_CATEGORY);
            st.execute(CREATE_PET_BREED);
            execLenient(st, ALTER_BREED_TEMPERAMENT);
            execLenient(st, ALTER_BREED_CARE_LEVEL);
            execLenient(st, ALTER_BREED_SUITABLE_FOR);
            st.execute(SEED_PET_CATEGORY);
            seedBreedsIfEmpty(st);
            log.info("数据表 aurora.pet_category / pet_breed 已就绪（分类 5 类，品种初始数据已写入）");
            st.execute(CREATE_PET_FRIEND);
            st.execute(CREATE_PET_MESSAGE);
            log.info("数据表 aurora.pet_friend / pet_message 已就绪（好友关系 + 私信）");
            st.execute(CREATE_PET_KNOWLEDGE);
            seedKnowledgeIfEmpty(st);
            log.info("数据表 aurora.pet_knowledge 已就绪（知识课堂）");
        } catch (Exception e) {
            log.error("建库建表失败：{}", e.getMessage(), e);
            throw new IllegalStateException("Schema 初始化失败，请检查 MySQL 是否启动 / 账号密码是否正确", e);
        }
    }

    /**
     * 宽松执行 DDL：老库补列时列已存在会抛 MySQL 1060（Duplicate column），静默跳过。
     * 其余异常照常上抛，避免吞掉真正的建表错误。
     */
    private void execLenient(Statement st, String sql) throws Exception {
        try {
            st.execute(sql);
        } catch (Exception e) {
            if (e instanceof java.sql.SQLSyntaxErrorException
                    && ((java.sql.SQLSyntaxErrorException) e).getErrorCode() == 1060) {
                log.info("列已存在，跳过补列: {}", sql);
                return;
            }
            throw e;
        }
    }

    /** 品种表为空时才灌入初始数据，避免每次启动重置用户自行维护的品种 */
    private void seedBreedsIfEmpty(Statement st) throws Exception {
        try (var rs = st.executeQuery(COUNT_PET_BREED)) {
            if (rs.next() && rs.getInt(1) > 0) {
                log.info("pet_breed 已有数据，跳过初始品种写入");
                return;
            }
        }
        st.execute(SEED_PET_BREED);
    }

    /**
     * 知识课堂初始文章：仅当 pet_knowledge 表为空时写入；之后全部由后台管理系统维护，
     * 这里不再覆盖（避免把管理员改过的文章改回去）。
     */
    private void seedKnowledgeIfEmpty(Statement st) throws Exception {
        try (var rs = st.executeQuery("SELECT COUNT(*) FROM aurora.pet_knowledge")) {
            if (rs.next() && rs.getInt(1) > 0) {
                log.info("pet_knowledge 已有数据，跳过初始知识写入");
                return;
            }
        }
        com.fasterxml.jackson.databind.ObjectMapper om = new com.fasterxml.jackson.databind.ObjectMapper();
        String insert = "INSERT INTO aurora.pet_knowledge "
                + "(cat, title, summary, tags, content, views, created_at, updated_at) "
                + "VALUES (?,?,?,?,?,0,NOW(),NOW())";
        int n = 0;
        try (PreparedStatement ps = st.getConnection().prepareStatement(insert)) {
            for (Map<String, Object> a : KnowledgeSeedData.ARTICLES) {
                ps.setString(1, String.valueOf(a.get("cat")));
                ps.setString(2, String.valueOf(a.get("title")));
                ps.setString(3, String.valueOf(a.get("summary")));
                ps.setString(4, om.writeValueAsString(a.get("tags")));
                ps.setString(5, om.writeValueAsString(a.get("sections")));
                ps.addBatch();
                n++;
            }
            ps.executeBatch();
        }
        log.info("已写入 {} 篇知识课堂初始文章", n);
    }

    /**
     * 播种后台管理员账号（app_user 表，密码 BCrypt 哈希后落库）。
     * 仅当该用户名不存在时写入，幂等：已存在（或已被改名）则跳过，不覆盖已有密码。
     */
    private void seedAdminIfAbsent(Statement st) throws Exception {
        String check = "SELECT COUNT(*) FROM aurora.app_user WHERE LOWER(username) = ?";
        boolean exists = false;
        try (PreparedStatement ps = st.getConnection().prepareStatement(check)) {
            ps.setString(1, adminUsername.toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                exists = rs.next() && rs.getInt(1) > 0;
            }
        }

        if (exists) {
            // 已存在：确保其为管理员（role=0）；密码仅在「仍是明文」时才重置为配置默认值
            // （2026-11 起密码统一 BCrypt 加密，哈希以 $2 开头，绝不能动）
            String fix = """
                    UPDATE aurora.app_user
                       SET role = 0,
                           nickname = ?,
                           password = IF(password NOT LIKE '$2%', ?, password)
                     WHERE LOWER(username) = ?
                    """;
            try (PreparedStatement ps = st.getConnection().prepareStatement(fix)) {
                ps.setString(1, "管理员");
                ps.setString(2, passwordEncoder.encode(adminDefaultPassword));
                ps.setString(3, adminUsername.toLowerCase());
                ps.executeUpdate();
            }
            log.info("管理员账号 {} 已就绪（role=0；仅明文密码会被重置为配置默认值，BCrypt 哈希不动）", adminUsername);
            return;
        }

        String insert = """
                INSERT INTO aurora.app_user (username, email, nickname, password, role, created_at, updated_at)
                VALUES (?, NULL, ?, ?, 0, NOW(), NOW())
                """;
        try (PreparedStatement ps = st.getConnection().prepareStatement(insert)) {
            ps.setString(1, adminUsername);
            ps.setString(2, "管理员");
            ps.setString(3, passwordEncoder.encode(adminDefaultPassword)); // BCrypt 加密入库
            ps.executeUpdate();
        }
        log.info("已创建后台管理员账号: {}（role=0，BCrypt 加密密码）", adminUsername);
    }

    /** BCrypt 编码器（只用于启动期迁移，独立于业务层 PasswordUtil） */
    private final org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder passwordEncoder =
            new org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder();

    /**
     * 密码策略迁移（2026-11 反向修复）：此前一段迁移逻辑会在每次启动把 BCrypt 哈希
     * 重置回明文（明文时代的遗留），已删除。现在反过来：把仍是明文的密码升级为 BCrypt 哈希，
     * 用户无需重新登录即可完成迁移。
     */
    private void upgradePlaintextPasswords(Statement st) throws Exception {
        final String selectPlain =
                "SELECT id, username, password FROM aurora.app_user WHERE password NOT LIKE '$2%'";
        var ids = new ArrayList<Long>();
        var hashes = new ArrayList<String>();
        var targets = new ArrayList<String>();
        try (PreparedStatement ps = st.getConnection().prepareStatement(selectPlain);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ids.add(rs.getLong("id"));
                hashes.add(passwordEncoder.encode(rs.getString("password")));
                targets.add(rs.getString("username"));
            }
        }
        if (ids.isEmpty()) return;

        String upd = "UPDATE aurora.app_user SET password = ? WHERE id = ?";
        try (PreparedStatement ps = st.getConnection().prepareStatement(upd)) {
            for (int i = 0; i < ids.size(); i++) {
                ps.setString(1, hashes.get(i));
                ps.setLong(2, ids.get(i));
                ps.addBatch();
            }
            ps.executeBatch();
        }
        log.info("[密码迁移] 已把 {} 个明文密码账号升级为 BCrypt：{}", targets.size(), targets);
    }
}
