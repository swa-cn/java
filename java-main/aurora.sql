/*
 Navicat Premium Dump SQL

 Source Server         : test
 Source Server Type    : MySQL
 Source Server Version : 80039 (8.0.39)
 Source Host           : localhost:3306
 Source Schema         : aurora

 Target Server Type    : MySQL
 Target Server Version : 80039 (8.0.39)
 File Encoding         : 65001

 Date: 23/12/2026 09:56:40
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for app_user
-- ----------------------------
DROP TABLE IF EXISTS `app_user`;
CREATE TABLE `app_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `email` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `nickname` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `birthday` date NULL DEFAULT NULL,
  `tags` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime NULL DEFAULT NULL,
  `updated_at` datetime NULL DEFAULT NULL,
  `role` tinyint NOT NULL DEFAULT 1,
  `avatar` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC) USING BTREE,
  UNIQUE INDEX `uk_email`(`email` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户账户' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of app_user
-- ----------------------------
INSERT INTO `app_user` VALUES (3, 'eee', NULL, '33', NULL, NULL, '$2a$10$VQnTzzPSr.NrKRAZNxAEuOV44z.c51aYAfaV3zynMuWxSOVmIMAhm', '2026-10-23 16:47:50', '2026-11-16 11:14:54', 1, NULL);
INSERT INTO `app_user` VALUES (4, 'rrr', NULL, '44', NULL, NULL, '$2a$10$h45hCRiZST2bSXHXi/r4VuCu3XbdVIrBuK3sSvVpzslicUrtV/z5O', '2026-10-23 16:48:40', '2026-10-23 16:48:40', 1, NULL);
INSERT INTO `app_user` VALUES (5, 'admin', 'admin@aurora.pet', '管理员', '2026-01-01', '[\"猫奴\",\"吃货\"]', '$2a$10$U8MRD3K.TdOWSYHAWpCqEezfXpoSKbDJ5y9uM1hg5.l1QGkreQDB6', '2026-10-26 11:04:18', '2026-12-04 16:44:19', 0, NULL);
INSERT INTO `app_user` VALUES (6, 'qqq', NULL, '11', NULL, NULL, '$2a$10$mhowlnAVZzB7maCQLPpNN.odqhLWW5XDyoCTNa5yFsJkNw20M7r/S', '2026-10-28 08:58:05', '2026-10-28 08:58:05', 0, NULL);
INSERT INTO `app_user` VALUES (11, 'Jelee_178', NULL, '渔舟唱晚', '2007-02-07', NULL, '$2a$10$YRWIvNpFYIn3W0ra9Y6mmOcuTmf3/5n9f9ouGM7t98vrEndHu7cSu', '2026-11-25 08:46:26', '2026-11-25 08:50:23', 1, NULL);
INSERT INTO `app_user` VALUES (12, 'wwwww', NULL, NULL, NULL, NULL, '$2a$10$d7CH9PYTHqFR64w.uoSPgeemBNCxmR3DMlHbQ/Gze0IIsjcOR.2iy', '2026-11-25 08:48:07', '2026-11-25 08:48:07', 0, NULL);
INSERT INTO `app_user` VALUES (13, 'yyyy', NULL, 'yyy', NULL, NULL, '$2a$10$rj9Pmc0skVjCsObz7x/I1.Pc/dutERkm3O2mVY6Iq8clqX/0vyyDq', '2026-11-25 08:48:12', '2026-11-25 08:48:12', 1, NULL);
INSERT INTO `app_user` VALUES (14, 'Abc', NULL, 'Abc', NULL, NULL, '$2a$10$PH3YR2ASHMm5Dft12OqFFuIOLBSGLm2jlxqo9zxnnd8QW6nCHc23a', '2026-11-25 08:49:44', '2026-11-25 08:49:44', 1, NULL);

-- ----------------------------
-- Table structure for pet
-- ----------------------------
DROP TABLE IF EXISTS `pet`;
CREATE TABLE `pet`  (
  `id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '宠物ID',
  `user_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属用户',
  `species_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '种类ID',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '宠物昵称',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'egg' COMMENT 'egg=蛋, hatched=已孵化',
  `intimacy` int NOT NULL DEFAULT 0 COMMENT '亲密度 0~100',
  `satiety` int NOT NULL DEFAULT 60 COMMENT '饱食度 0~100',
  `mood` int NOT NULL DEFAULT 80 COMMENT '心情 0~100',
  `created_at` bigint NOT NULL COMMENT '领养时间',
  `hatched_at` bigint NULL DEFAULT NULL COMMENT '孵化时间',
  `last_fed` bigint NOT NULL DEFAULT 0 COMMENT '上次喂食时间戳',
  `last_interact` bigint NOT NULL DEFAULT 0 COMMENT '上次互动时间戳',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_pet_user`(`user_key` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户宠物' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet
-- ----------------------------
INSERT INTO `pet` VALUES ('p1a1b1f65c92245', 'eee', 'cat', '???', 'hatched', 22, 44, 76, 1793987075218, 1793987082135, 0, 1795160875866);
INSERT INTO `pet` VALUES ('p1a1c816e6c9dbe', 'admin', 'hamster', '11', 'hatched', 59, 97, 97, 1794358306505, 1794358379454, 1797217713196, 1796370611169);
INSERT INTO `pet` VALUES ('p1a1e263078341e0', 'admin', 'rabbit', '垂耳兔', 'hatched', 22, 88, 79, 1794799503235, 1794799522278, 1795161676516, 1795161667540);
INSERT INTO `pet` VALUES ('p1a1f7fa2764a0b8', 'admin', 'fish', '小金鱼', 'hatched', 38, 48, 92, 1795161728868, 1795161751638, 0, 1797990831872);
INSERT INTO `pet` VALUES ('p1a1f7fb7ebc664a', 'rrr', 'bird', '玄凤鹦鹉', 'hatched', 6, 73, 73, 1795161816764, 1795161834183, 1795162053934, 0);
INSERT INTO `pet` VALUES ('p1a1f7fc1311b630', 'rrr', 'dog', '小柯基', 'hatched', 5, 48, 70, 1795161854737, 1795161915836, 0, 1795162041861);
INSERT INTO `pet` VALUES ('p1a2102c2dc4b25', 'admin', 'cat', '布偶猫', 'hatched', 27, 96, 95, 1795567660484, 1795567676906, 1796977234235, 1796978209618);
INSERT INTO `pet` VALUES ('p1a2102cfab053fe', 'Jelee_178', 'cat', '布偶猫', 'egg', 0, 60, 80, 1795567712944, NULL, 0, 0);
INSERT INTO `pet` VALUES ('p1a2102ea652dd05', 'Abc', 'cat', '布偶猫', 'hatched', 12, 52, 82, 1795567822418, 1795567867228, 0, 1795567871102);
INSERT INTO `pet` VALUES ('p1a27275a1a0b482', 'admin', 'dog', '小柯基', 'hatched', 0, 58, 78, 1797216641440, 1797219262172, 0, 0);
INSERT INTO `pet` VALUES ('p1a27275ac07e996', 'admin', 'bird', '玄凤鹦鹉', 'hatched', 8, 83, 83, 1797216644103, 1797219315895, 1797219316191, 0);
INSERT INTO `pet` VALUES ('p1a2727fd248599d', 'admin', 'hamster', '三线仓鼠', 'hatched', 2, 58, 80, 1797217309256, 1797219317126, 0, 1797219724037);
INSERT INTO `pet` VALUES ('p1a2a06aee967133', 'admin', 'cat', '布偶猫', 'egg', 0, 60, 80, 1797987692183, NULL, 0, 0);

-- ----------------------------
-- Table structure for pet_achievement_claim
-- ----------------------------
DROP TABLE IF EXISTS `pet_achievement_claim`;
CREATE TABLE `pet_achievement_claim`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户标识',
  `achievement_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '成就ID',
  `claimed_at` bigint NOT NULL COMMENT '领取时间戳',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_achv_claim`(`user_key` ASC, `achievement_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '成就奖励领取记录(每用户每成就一次)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_achievement_claim
-- ----------------------------
INSERT INTO `pet_achievement_claim` VALUES (2, 'admin', 'hatch1', 1795405205540);
INSERT INTO `pet_achievement_claim` VALUES (3, 'admin', 'friends3', 1795568878771);
INSERT INTO `pet_achievement_claim` VALUES (4, 'admin', 'pets3', 1795568879842);

-- ----------------------------
-- Table structure for pet_breed
-- ----------------------------
DROP TABLE IF EXISTS `pet_breed`;
CREATE TABLE `pet_breed`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `category_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `name` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `image` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `sort_no` int NOT NULL DEFAULT 0,
  `temperament` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `care_level` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `suitable_for` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category_sort`(`category_id` ASC, `sort_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '宠物品种目录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_breed
-- ----------------------------
INSERT INTO `pet_breed` VALUES (1, 'cat', '布偶猫', '/images/pets/cat.png', '温顺黏人，蓝眼睛像小天使', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (2, 'cat', '英国短毛猫', '/images/pets/cat_british.png', '圆脸胖墩，慵懒小可爱', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (3, 'cat', '缅因猫', '/images/pets/cat_maine.png', '体型巨大，温柔的毛毛怪', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (4, 'cat', '橘猫', '/images/pets/cat_orange.png', '十橘九胖，干饭第一名', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (5, 'cat', '暹罗猫', '/images/pets/cat_siamese.png', '话痨小煤球，超爱撒娇', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (6, 'dog', '柯基', '/images/pets/dog.png', '蜜桃臀小短腿，快乐源泉', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (7, 'dog', '金毛', '/images/pets/dog_golden.png', '暖男代表，温柔大暖炉', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (8, 'dog', '柴犬', '/images/pets/dog_shiba.png', '表情包担当，倔强又可爱', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (9, 'dog', '哈士奇', '/images/pets/dog_husky.png', '行走的拆迁队，二哈本哈', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (10, 'dog', '边牧', '/images/pets/dog_border.png', '狗界智商天花板，运动健将', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (11, 'small', '仓鼠', '/images/pets/hamster.png', '腮帮子仓库，囤粮小能手', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (12, 'small', '龙猫', '/images/pets/small_chinchilla.png', '软糯棉花糖，怕热小公主', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (13, 'small', '兔子', '/images/pets/small_rabbit.png', '长耳吃货，安静又软萌', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (14, 'small', '荷兰猪', '/images/pets/small_guinea.png', '咕咕叫的小胖墩，超亲人', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (15, 'bird', '鹦鹉', '/images/pets/bird.png', '模仿达人，话痨小歌手', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (16, 'bird', '文鸟', '/images/pets/bird_bunting.png', '圆滚滚小白团，安静温顺', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (17, 'bird', '玄凤', '/images/pets/bird_cockatiel.png', '黄冠腮红，吹口哨高手', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (18, 'bird', '鸽子', '/images/pets/bird_pigeon.png', '和平使者，咕咕小邮差', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (19, 'fish', '金鱼', '/images/pets/fish.png', '圆肚小福星，慢悠悠摆尾', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (20, 'fish', '锦鲤', '/images/pets/fish_koi.png', '好运象征，池中花团锦簇', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (21, 'fish', '斗鱼', '/images/pets/fish_betta.png', '飘逸长鳍，孤傲小武士', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (22, 'fish', '热带鱼', '/images/pets/fish_tropical.png', '色彩斑斓，群游小精灵', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (25, 'reptile', '乌龟', '/images/pets/reptile_turtle.png', '慢悠悠的小寿星，背壳藏着小宇宙', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (26, 'reptile', '蜥蜴', '/images/pets/reptile_lizard.png', '攀爬小能手，鳞片闪着微光', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (27, 'reptile', '守宫', '/images/pets/reptile_gecko.png', '豹纹小可爱，夜里睁着大眼睛', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (28, 'exotic', '刺猬', '/images/pets/exotic_hedgehog.png', '软刺小团子，捧着苹果撒娇', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (29, 'exotic', '狐狸', '/images/pets/exotic_fox.png', '蓬松大尾巴，机灵又黏人', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (30, 'exotic', '浣熊', '/images/pets/exotic_raccoon.png', '黑眼罩小淘气，洗东西爱好者', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (31, 'farm', '小羊', '/images/pets/farm_sheep.png', '卷卷羊毛云朵，咩咩叫的小甜心', 1, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (32, 'farm', '小猪', '/images/pets/farm_pig.png', '圆滚滚小粉团，卷尾巴小懒虫', 2, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (33, 'farm', '小鸭', '/images/pets/farm_duck.png', '黄茸茸小水手，摇摇摆摆跟着走', 3, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (34, 'cat', '三花猫', '/images/pets/cat_calico.png', '三色小仙女，温柔又亲人', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (35, 'dog', '泰迪', '/images/pets/dog_poodle.png', '卷毛小玩偶，机灵又粘人', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (36, 'small', '蜜袋鼯', '/images/pets/small_sugar_glider.png', '会飞的小糖果，夜里撒娇', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (37, 'small', '沙鼠', '/images/pets/small_gerbil.png', '捧着瓜子的小圆球，爱囤粮', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (38, 'bird', '虎皮鹦鹉', '/images/pets/bird_budgie.png', '斑纹小歌手，学舌小天才', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (39, 'bird', '牡丹鹦鹉', '/images/pets/bird_lovebird.png', '粉色小情侣，甜到犯规', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (40, 'fish', '孔雀鱼', '/images/pets/fish_guppy.png', '拖着彩虹裙摆，水中舞娘', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (41, 'fish', '小丑鱼', '/images/pets/fish_clownfish.png', '橙白小丑服，海葵里捉迷藏', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (42, 'reptile', '陆龟', '/images/pets/reptile_tortoise.png', '背着小房子的慢悠悠旅行家', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (43, 'reptile', '变色龙', '/images/pets/reptile_chameleon.png', '伪装大师，情绪写在身上', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (44, 'reptile', '玉米蛇', '/images/pets/reptile_cornsnake.png', '橙白小玉米，温顺不吓人', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (45, 'exotic', '耳廓狐', '/images/pets/exotic_fennec.png', '大耳朵小雷达，沙漠萌主', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (46, 'exotic', '水獭', '/images/pets/exotic_otter.png', '抱着贝壳仰泳，撒娇高手', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (47, 'exotic', '雪貂', '/images/pets/exotic_ferret.png', '细长小懒虫，蜷成团秒睡', 6, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (48, 'farm', '小牛', '/images/pets/farm_calf.png', '黑白花小奶球，叼着三叶草', 4, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (49, 'farm', '小马', '/images/pets/farm_pony.png', '蓬松小鬃毛，哒哒哒跑圈圈', 5, NULL, NULL, NULL);
INSERT INTO `pet_breed` VALUES (50, 'farm', '小鹅', '/images/pets/farm_gosling.png', '毛茸茸小管家，嘎嘎嘎巡逻', 6, NULL, NULL, NULL);

-- ----------------------------
-- Table structure for pet_category
-- ----------------------------
DROP TABLE IF EXISTS `pet_category`;
CREATE TABLE `pet_category`  (
  `id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `name` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `icon` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `color` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `image` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `sort_no` int NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_sort`(`sort_no` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '宠物分类目录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_category
-- ----------------------------
INSERT INTO `pet_category` VALUES ('bird', '鸟类', '啾', '#3ec4a8', '/images/pets/bird.png', 4);
INSERT INTO `pet_category` VALUES ('cat', '猫类', '喵', '#ff6fa8', '/images/pets/cat.png', 1);
INSERT INTO `pet_category` VALUES ('dog', '狗类', '汪', '#ff8a5c', '/images/pets/dog.png', 2);
INSERT INTO `pet_category` VALUES ('exotic', '异宠', '奇', '#b06ad6', '/images/pets/exotic.png', 7);
INSERT INTO `pet_category` VALUES ('farm', '农场萌宠', '牧', '#e8a33d', '/images/pets/farm.png', 8);
INSERT INTO `pet_category` VALUES ('fish', '水族', '鱼', '#4ab3e8', '/images/pets/fish.png', 5);
INSERT INTO `pet_category` VALUES ('reptile', '爬宠', '爬', '#2eb872', '/images/pets/reptile.png', 6);
INSERT INTO `pet_category` VALUES ('small', '小宠', '啮', '#8b7bff', '/images/pets/hamster.png', 3);

-- ----------------------------
-- Table structure for pet_follow
-- ----------------------------
DROP TABLE IF EXISTS `pet_follow`;
CREATE TABLE `pet_follow`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `follower_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `followee_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_follower_followee`(`follower_key` ASC, `followee_key` ASC) USING BTREE,
  INDEX `idx_followee`(`followee_key` ASC) USING BTREE,
  INDEX `idx_follower`(`follower_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户关注关系' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_follow
-- ----------------------------

-- ----------------------------
-- Table structure for pet_friend
-- ----------------------------
DROP TABLE IF EXISTS `pet_friend`;
CREATE TABLE `pet_friend`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `owner_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `friend_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `friend_name` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'manual',
  `created_at` datetime NULL DEFAULT NULL,
  `accepted_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_owner_friend`(`owner_key` ASC, `friend_key` ASC) USING BTREE,
  INDEX `idx_owner_status`(`owner_key` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '好友关系' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_friend
-- ----------------------------
INSERT INTO `pet_friend` VALUES (1, 'cutetest01', 'cutetest02', '测试02', 'friend', 'manual', '2026-10-23 16:42:42', '2026-10-23 16:42:42');
INSERT INTO `pet_friend` VALUES (2, 'cutetest02', 'cutetest01', 'cutetest01', 'friend', 'manual', '2026-10-23 16:42:42', '2026-10-23 16:42:42');
INSERT INTO `pet_friend` VALUES (3, 'rrr', 'eee', '33', 'friend', 'post', '2026-10-23 16:48:47', '2026-10-23 16:49:03');
INSERT INTO `pet_friend` VALUES (4, 'eee', 'rrr', '44', 'friend', 'post', '2026-10-23 16:49:03', '2026-10-23 16:49:03');
INSERT INTO `pet_friend` VALUES (5, 'admin', 'rrr', '44', 'pending', 'comment', '2026-10-28 08:56:52', NULL);
INSERT INTO `pet_friend` VALUES (6, 'admin', 'eee', '33', 'friend', 'post', '2026-10-28 08:56:54', '2026-10-28 08:59:53');
INSERT INTO `pet_friend` VALUES (7, 'qqq', 'eee', '33', 'friend', 'post', '2026-10-28 08:59:34', '2026-10-28 08:59:53');
INSERT INTO `pet_friend` VALUES (8, 'qqq', 'rrr', '44', 'pending', 'comment', '2026-10-28 08:59:34', NULL);
INSERT INTO `pet_friend` VALUES (9, 'eee', 'qqq', '11', 'friend', 'post', '2026-10-28 08:59:53', '2026-10-28 08:59:53');
INSERT INTO `pet_friend` VALUES (10, 'eee', 'admin', '管理员', 'friend', 'post', '2026-10-28 08:59:53', '2026-10-28 08:59:53');
INSERT INTO `pet_friend` VALUES (11, 'wwwww', 'eee', '33', 'pending', 'post', '2026-11-25 08:48:31', NULL);
INSERT INTO `pet_friend` VALUES (12, 'wwwww', 'rrr', '44', 'pending', 'comment', '2026-11-25 08:48:38', NULL);
INSERT INTO `pet_friend` VALUES (13, 'wwwww', 'admin', '管理员', 'friend', 'comment', '2026-11-25 08:48:39', '2026-11-25 09:05:46');
INSERT INTO `pet_friend` VALUES (14, 'yyyy', 'rrr', '44', 'pending', 'comment', '2026-11-25 08:49:05', NULL);
INSERT INTO `pet_friend` VALUES (15, 'yyyy', 'admin', '管理员', 'friend', 'comment', '2026-11-25 08:49:06', '2026-11-25 09:05:37');
INSERT INTO `pet_friend` VALUES (16, 'yyyy', 'eee', '33', 'pending', 'post', '2026-11-25 08:49:09', NULL);
INSERT INTO `pet_friend` VALUES (17, 'wwwww', 'yyyy', 'yyy', 'friend', 'comment', '2026-11-25 08:50:27', '2026-11-25 08:50:36');
INSERT INTO `pet_friend` VALUES (18, 'yyyy', 'wwwww', 'wwwww', 'friend', 'comment', '2026-11-25 08:50:36', '2026-11-25 08:50:36');
INSERT INTO `pet_friend` VALUES (19, 'admin', 'yyyy', 'yyy', 'friend', 'comment', '2026-11-25 09:05:37', '2026-11-25 09:05:37');
INSERT INTO `pet_friend` VALUES (20, 'admin', 'wwwww', 'wwwww', 'friend', 'comment', '2026-11-25 09:05:46', '2026-11-25 09:05:46');

-- ----------------------------
-- Table structure for pet_gift_log
-- ----------------------------
DROP TABLE IF EXISTS `pet_gift_log`;
CREATE TABLE `pet_gift_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '赠送方',
  `friend_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '领取方',
  `gift_date` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日期 yyyy-MM-dd',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT 'pending=待领取 claimed=已领取',
  `claimed_at` bigint NULL DEFAULT NULL COMMENT '领取时间戳',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gift`(`user_key` ASC, `friend_key` ASC, `gift_date` ASC) USING BTREE,
  INDEX `idx_gift_recipient`(`friend_key` ASC, `status` ASC) USING BTREE,
  INDEX `idx_gift_user`(`user_key` ASC, `gift_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '好友赠送记录（真实赠送/领取）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_gift_log
-- ----------------------------
INSERT INTO `pet_gift_log` VALUES (2, 'admin', 'eee', '2026-11-16', 'claimed', 1795160774342);
INSERT INTO `pet_gift_log` VALUES (3, 'admin', 'eee', '2026-11-20', 'claimed', 1795160778468);
INSERT INTO `pet_gift_log` VALUES (4, 'eee', 'admin', '2026-11-20', 'claimed', 1795160926900);
INSERT INTO `pet_gift_log` VALUES (5, 'eee', 'qqq', '2026-11-20', 'pending', NULL);
INSERT INTO `pet_gift_log` VALUES (6, 'eee', 'rrr', '2026-11-20', 'claimed', 1795161914262);
INSERT INTO `pet_gift_log` VALUES (7, 'admin', 'eee', '2026-11-25', 'pending', NULL);
INSERT INTO `pet_gift_log` VALUES (8, 'admin', 'yyyy', '2026-11-25', 'pending', NULL);
INSERT INTO `pet_gift_log` VALUES (9, 'admin', 'wwwww', '2026-11-25', 'pending', NULL);

-- ----------------------------
-- Table structure for pet_interact_log
-- ----------------------------
DROP TABLE IF EXISTS `pet_interact_log`;
CREATE TABLE `pet_interact_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `interact_date` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日期 yyyy-MM-dd',
  `interact_count` int NOT NULL DEFAULT 0 COMMENT '当日已摸次数',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_interact`(`user_key` ASC, `interact_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '每日互动次数' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_interact_log
-- ----------------------------
INSERT INTO `pet_interact_log` VALUES (2, 'eee', '2026-11-07', 5);
INSERT INTO `pet_interact_log` VALUES (3, 'admin', '2026-11-11', 5);
INSERT INTO `pet_interact_log` VALUES (4, 'admin', '2026-11-16', 5);
INSERT INTO `pet_interact_log` VALUES (5, 'admin', '2026-11-20', 5);
INSERT INTO `pet_interact_log` VALUES (6, 'eee', '2026-11-20', 1);
INSERT INTO `pet_interact_log` VALUES (7, 'rrr', '2026-11-20', 1);
INSERT INTO `pet_interact_log` VALUES (8, 'admin', '2026-11-25', 2);
INSERT INTO `pet_interact_log` VALUES (9, 'Abc', '2026-11-25', 5);
INSERT INTO `pet_interact_log` VALUES (10, 'admin', '2026-12-04', 4);
INSERT INTO `pet_interact_log` VALUES (11, 'admin', '2026-12-11', 5);
INSERT INTO `pet_interact_log` VALUES (12, 'admin', '2026-12-14', 2);
INSERT INTO `pet_interact_log` VALUES (13, 'admin', '2026-12-23', 5);

-- ----------------------------
-- Table structure for pet_knowledge
-- ----------------------------
DROP TABLE IF EXISTS `pet_knowledge`;
CREATE TABLE `pet_knowledge`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cat` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'all',
  `title` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `summary` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `tags` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `content` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `views` bigint NOT NULL DEFAULT 0,
  `created_at` datetime NULL DEFAULT NULL,
  `updated_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_cat`(`cat` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '养宠知识文章' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_knowledge
-- ----------------------------
INSERT INTO `pet_knowledge` VALUES (1, 'cat', '新手养猫入门清单', '接猫回家前该准备什么、第一周怎么过渡，一篇说清。', '[\"新手\",\"准备\",\"用品\"]', '[{\"h\":\"接猫前的准备\",\"p\":\"提前备好猫粮（先问原主人喂的是什么牌子，避免突然换粮导致腹泻）、猫砂盆、猫砂、食盆水盆、猫抓板和一个可以让猫躲起来的半封闭窝。房间收好电线、百合花（对猫剧毒）和小零件。\"},{\"h\":\"到家第一周\",\"p\":\"把猫放到一个安静的小房间里，打开航空箱让它自己出来，不要强行抱或追。前几天只在这一个房间活动，吃喝如厕正常、开始主动探索后再逐步开放其他区域。\"},{\"h\":\"换粮要慢\",\"p\":\"换粮用 7 天过渡法：新粮比例从 25% 逐步加到 100%，混着喂，肠胃最不容易出问题。\"}]', 10, '2026-10-28 09:45:49', '2026-11-25 08:47:14');
INSERT INTO `pet_knowledge` VALUES (2, 'cat', '猫咪疫苗时间表', '猫三联、狂犬疫苗什么时候打、要不要每年补一针。', '[\"疫苗\",\"健康\",\"幼猫\"]', '[{\"h\":\"基础免疫\",\"p\":\"幼猫 8-9 周龄打第一针猫三联（防猫瘟、杯状病毒、疱疹病毒），之后每隔 3-4 周各补一针，共 2-3 针；最后一针在 16 周龄以后打完。狂犬疫苗一般 12 周龄后接种一针。\"},{\"h\":\"加强针\",\"p\":\"成年猫之后每 1-3 年加强一次，具体听兽医根据抗体水平和生活方式评估，室内猫和散养猫的方案不一样。\"},{\"h\":\"注意事项\",\"p\":\"疫苗要在健康状态下接种，感冒、拉肚子期间先治病。打完针留院观察 20-30 分钟再走。\"}]', 6, '2026-10-28 09:45:49', '2026-11-25 08:47:23');
INSERT INTO `pet_knowledge` VALUES (3, 'cat', '猫咪驱虫这样做', '体内体外、频率多少、用什么药一次讲明白。', '[\"驱虫\",\"健康\"]', '[{\"h\":\"体外驱虫（跳蚤、虱子）\",\"p\":\"滴剂拨开后颈毛发滴在皮肤上，猫舔不到的位置。频率一般每月一次；纯室内猫且环境干净可以放宽到 1-2 个月一次。\"},{\"h\":\"体内驱虫（蛔虫、绦虫等）\",\"p\":\"幼猫 6、8、12 周龄各驱一次，之后每 3 个月一次；喂生骨肉或爱捕猎的猫要更勤。\"},{\"h\":\"用药注意\",\"p\":\"认准猫用驱虫药，犬用药物里的某些成分（如氯菊酯）对猫剧毒。体重决定剂量，用药前称一下体重。\"}]', 4, '2026-10-28 09:45:49', '2026-11-25 08:47:26');
INSERT INTO `pet_knowledge` VALUES (4, 'cat', '猫咪喂食与饮食禁忌', '喂多少次、喝多少水，以及那些绝对不能碰的东西。', '[\"喂食\",\"禁忌\",\"饮水\"]', '[{\"h\":\"喂食频率\",\"p\":\"幼猫（2-6 月龄）一天 3-4 顿少食多餐；成年猫一天 2-3 顿即可。定量定时比自由采食更容易监控食欲变化。\"},{\"h\":\"喝水很重要\",\"p\":\"猫天生不爱喝水，慢性缺水容易伤肾和泌尿系统。多放几个水碗、用水循环泵或喂湿粮罐头都能明显增加饮水量。\"},{\"h\":\"危险食物清单\",\"p\":\"巧克力、洋葱、大蒜、葡萄/葡萄干、木糖醇、酒精、生鸡蛋清都不能喂；百合花全株对猫剧毒，养猫家里不要出现。牛奶多数猫乳糖不耐受，喝了容易腹泻。\"}]', 2, '2026-10-28 09:45:49', '2026-10-30 15:58:18');
INSERT INTO `pet_knowledge` VALUES (5, 'dog', '狗狗社会化黄金期', '3-14 周龄是性格塑造的关键窗口，错过很难补。', '[\"训练\",\"幼犬\",\"社会化\"]', '[{\"h\":\"什么是社会化\",\"p\":\"让幼犬在 3-14 周龄的敏感期里，安全地接触各种各样的人（戴帽子、打伞、小孩）、声音（吸尘器、雷声）、车辆和其他友善的狗，形成「这些都没什么大不了」的经验。\"},{\"h\":\"怎么做\",\"p\":\"每次接触保持短、愉快、可退出。幼犬主动想探索就鼓励，害怕就拉开距离，绝不硬塞。疫苗没打齐前可以抱着出门看世界，不落地也有用。\"},{\"h\":\"错过会怎样\",\"p\":\"缺乏社会化的狗成年后更容易胆小、敏感、对陌生人和狗过度反应，后天改善需要花数倍的时间。\"}]', 1, '2026-10-28 09:45:49', '2026-10-28 09:47:17');
INSERT INTO `pet_knowledge` VALUES (6, 'dog', '狗狗绝对不能吃的食物', '很多人食对狗有毒，这份黑名单请背下来。', '[\"食物\",\"禁忌\",\"安全\"]', '[{\"h\":\"高危食物\",\"p\":\"巧克力和咖啡因（可可碱中毒）、葡萄和葡萄干（急性肾衰）、木糖醇（口香糖、部分花生酱，血糖骤降）、洋葱大蒜（溶血）、酒精、夏威夷果。\"},{\"h\":\"容易被忽视的\",\"p\":\"煮熟的鸡鸭骨头会碎裂成尖刺，容易划伤食道；玉米芯、果核有噎住和梗阻风险；高盐高油的剩饭菜长期吃会伤胰腺和肾脏。\"},{\"h\":\"误食了怎么办\",\"p\":\"记下吃了什么、大概多少量、什么时候吃的，立刻联系宠物医院，2 小时内催吐效果最好，不要自己乱喂家庭药品。\"}]', 1, '2026-10-28 09:45:49', '2026-10-30 16:49:28');
INSERT INTO `pet_knowledge` VALUES (7, 'dog', '牵绳散步礼仪', '不爆冲、不捡食、会随行，散步才能人狗都开心。', '[\"散步\",\"训练\",\"牵引\"]', '[{\"h\":\"牵引是底线\",\"p\":\"市区一律牵绳：防车祸、防跑丢、防冲突。选 1.5-2 米的固定绳，伸缩绳不利于训练随行。\"},{\"h\":\"爆冲纠正\",\"p\":\"狗拉紧绳子人就停住，绳子松了才继续走，让狗明白「拉紧=走不了」。几周就能明显改善，配合零食奖励看你的位置。\"},{\"h\":\"捡食问题\",\"p\":\"走「S」路线绕开食物残渣，用「留下」口令加零食交换练习。散步前先喂七分饱，捡食动机也会下降。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (8, 'small', '仓鼠饲养要点', '必须单笼养、跑轮要够大，这些常识很多新手不知道。', '[\"仓鼠\",\"小宠\",\"笼子\"]', '[{\"h\":\"一鼠一笼\",\"p\":\"仓鼠是独居动物，合笼必打架，尤其叙利亚仓鼠（金丝熊）成年后同性也会互咬到重伤，务必一鼠一笼。\"},{\"h\":\"跑轮尺寸\",\"p\":\"跑轮太小会让仓鼠弓背奔跑，长期伤脊椎：侏儒类 21cm 以上，金丝熊 28cm 以上。垫料铺 15cm 以上满足打洞天性。\"},{\"h\":\"温度与食物\",\"p\":\"适宜温度 20-26℃，低于 10℃ 可能伪冬眠（危险！）。主粮为主，偶尔喂蔬菜水果小块，避开洋葱、大蒜、柑橘类。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (9, 'small', '兔子的正确饮食', '兔子不是只吃胡萝卜的，主食其实是草。', '[\"兔子\",\"饮食\",\"小宠\"]', '[{\"h\":\"牧草是主食\",\"p\":\"提摩西草等高纤维牧草要无限量供应，占饮食 80% 以上：纤维维持肠道蠕动，咀嚼磨牙防牙过长。6 月龄前可喂苜蓿草补钙。\"},{\"h\":\"兔粮与蔬菜\",\"p\":\"兔粮定量（体重的 2-3%），蔬菜逐样少量引入。胡萝卜糖分高只能当零食，「兔子吃胡萝卜」是动画里的误会。\"},{\"h\":\"危险信号\",\"p\":\"兔子 12 小时以上不吃不拉是急症（胃肠停滞），必须立刻就医，兔子耐饿能力很差，拖不得。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (10, 'bird', '鹦鹉饲养注意事项', '厨房油烟、不粘锅、风扇——家里处处是隐藏杀手。', '[\"鹦鹉\",\"鸟类\",\"安全\"]', '[{\"h\":\"呼吸系统极敏感\",\"p\":\"鸟类的呼吸系统非常娇弱：炒菜油烟、香水、杀虫喷雾、新家具的甲醛都可能致命。不粘锅空烧释放的聚四氟乙烯烟雾对鸟是剧毒，养鸟家庭烧饭要开窗通风或把鸟放远。\"},{\"h\":\"笼子与放飞\",\"p\":\"笼子宽度至少是翼展的 1.5 倍，站杆粗细要让脚爪握住后前后趾不重叠。放飞前关窗、收起吊扇、盖住镜面玻璃，防止撞伤。\"},{\"h\":\"喂食\",\"p\":\"只喂瓜子会脂肪超标，混合粮+滋养丸+少量蔬果更均衡；牛油果、巧克力、咖啡因对鸟有毒，苹果籽要去掉。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (11, 'fish', '观赏鱼换水与养水', '养鱼先养水：换水不是越勤越好，也不是越多越好。', '[\"换水\",\"水质\",\"养水\"]', '[{\"h\":\"新水要先「困」过\",\"p\":\"自来水含氯，直接加缸会伤鱼鳃和硝化细菌。接好水静置 24-48 小时，或用水质稳定剂除氯后再用。\"},{\"h\":\"换水节奏\",\"p\":\"稳定运行的缸每 1-2 周换一次，每次换 1/4 到 1/3 即可。一次全换会破坏硝化系统，水质反而崩。新水温度和缸内温差控制在 2℃ 以内。\"},{\"h\":\"过滤别洗太干净\",\"p\":\"滤材上住着硝化细菌，用原缸水轻轻漂洗就行，用自来水猛冲等于把「净水功臣」全冲掉。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (12, 'fish', '新鱼入缸四步走', '过温、过水、检疫、观察，直接倒缸是大忌。', '[\"过水\",\"开缸\",\"检疫\"]', '[{\"h\":\"过温\",\"p\":\"袋子不拆封整袋泡进缸里 15-20 分钟，让袋内水温慢慢接近缸温，避免温差应激。\"},{\"h\":\"过水\",\"p\":\"每隔几分钟往袋里舀一点缸水，让鱼适应新缸的酸碱度和硬度，累计换掉袋内一半以上的水再捞鱼入缸。袋里的水不要倒进缸。\"},{\"h\":\"检疫与观察\",\"p\":\"有条件先在检疫缸隔离观察 1-2 周；直接入缸的鱼前几天重点看是否擦缸、白点、缩鳍，早发现早处理。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (13, 'all', '宠物家庭小药箱', '体温计、碘伏、生理盐水……这些最好提前备好。', '[\"应急\",\"药箱\",\"健康\"]', '[{\"h\":\"常备物品\",\"p\":\"宠物体温计（肛温最准）、碘伏（皮肤消毒）、生理盐水（冲洗伤口眼睛）、无菌纱布、镊子、宠物专用电解质补液。人用感冒药、退烧药对猫狗可能致命，不要自行喂。\"},{\"h\":\"留好这条信息\",\"p\":\"把附近 24 小时宠物医院的位置和电话存在手机里，深夜出事时找医院最花时间。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');
INSERT INTO `pet_knowledge` VALUES (14, 'all', '这些情况请立刻就医', '判断不了要不要去医院时，看这一篇。', '[\"就医\",\"急救\",\"健康\"]', '[{\"h\":\"红色信号\",\"p\":\"呼吸困难、抽搐、腹部胀大（尤其狗的胃扭转）、误食有毒物质、生产超过 30 分钟无进展、尿闭（猫尤其危险）、大出血。这些是分秒必争的急症。\"},{\"h\":\"黄色信号\",\"p\":\"连续呕吐/腹泻超过 24 小时、精神萎靡躲藏、3 天不吃东西（幼猫幼犬 24 小时就要重视）、跛行持续 2 天。观察半天没好转就去医院。\"},{\"h\":\"去医院前\",\"p\":\"带上呕吐物/排泄物照片或样本、正在吃的药、既往病历，描述清楚发病时间和经过，能帮医生快很多。\"}]', 0, '2026-10-28 09:45:49', '2026-10-28 09:45:49');

-- ----------------------------
-- Table structure for pet_message
-- ----------------------------
DROP TABLE IF EXISTS `pet_message`;
CREATE TABLE `pet_message`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `owner_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `peer_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `peer_name` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `from_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `from_name` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `content` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `read_flag` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_owner_peer`(`owner_key` ASC, `peer_key` ASC) USING BTREE,
  INDEX `idx_owner_created`(`owner_key` ASC, `created_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户私信消息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_message
-- ----------------------------
INSERT INTO `pet_message` VALUES (1, 'cutetest01', 'cutetest02', '测试02', 'cutetest01', 'cutetest01', '你好呀 cutetest02!', 1, '2026-10-23 16:42:42');
INSERT INTO `pet_message` VALUES (2, 'cutetest02', 'cutetest01', 'cutetest01', 'cutetest01', 'cutetest01', '你好呀 cutetest02!', 0, '2026-10-23 16:42:42');
INSERT INTO `pet_message` VALUES (3, 'eee', 'rrr', '44', 'eee', '33', '1', 1, '2026-10-26 10:44:42');
INSERT INTO `pet_message` VALUES (4, 'rrr', 'eee', '33', 'eee', '33', '1', 1, '2026-10-26 10:44:42');
INSERT INTO `pet_message` VALUES (5, 'eee', 'rrr', '44', 'eee', '33', '哈喽', 1, '2026-10-26 10:56:49');
INSERT INTO `pet_message` VALUES (6, 'rrr', 'eee', '33', 'eee', '33', '哈喽', 1, '2026-10-26 10:56:49');
INSERT INTO `pet_message` VALUES (7, 'rrr', 'eee', '33', 'rrr', '44', '你好', 1, '2026-10-26 10:57:18');
INSERT INTO `pet_message` VALUES (8, 'eee', 'rrr', '44', 'rrr', '44', '你好', 1, '2026-10-26 10:57:18');
INSERT INTO `pet_message` VALUES (9, 'eee', 'rrr', '44', 'eee', '33', 'hl', 1, '2026-10-28 08:53:34');
INSERT INTO `pet_message` VALUES (10, 'rrr', 'eee', '33', 'eee', '33', 'hl', 1, '2026-10-28 08:53:34');
INSERT INTO `pet_message` VALUES (11, 'rrr', 'eee', '33', 'rrr', '44', 'te', 1, '2026-10-28 08:54:09');
INSERT INTO `pet_message` VALUES (12, 'eee', 'rrr', '44', 'rrr', '44', 'te', 1, '2026-10-28 08:54:09');
INSERT INTO `pet_message` VALUES (13, 'rrr', 'eee', '33', 'rrr', '44', 'fghgfj', 1, '2026-10-28 08:54:11');
INSERT INTO `pet_message` VALUES (14, 'eee', 'rrr', '44', 'rrr', '44', 'fghgfj', 1, '2026-10-28 08:54:11');
INSERT INTO `pet_message` VALUES (15, 'rrr', 'eee', '33', 'rrr', '44', 'dgd', 1, '2026-10-28 08:54:12');
INSERT INTO `pet_message` VALUES (16, 'eee', 'rrr', '44', 'rrr', '44', 'dgd', 1, '2026-10-28 08:54:12');
INSERT INTO `pet_message` VALUES (17, 'eee', 'admin', '管理员', 'eee', '33', '1', 1, '2026-10-30 16:04:06');
INSERT INTO `pet_message` VALUES (18, 'admin', 'eee', '33', 'eee', '33', '1', 1, '2026-10-30 16:04:06');
INSERT INTO `pet_message` VALUES (19, 'eee', 'admin', '管理员', 'eee', '33', '1', 1, '2026-10-30 16:35:03');
INSERT INTO `pet_message` VALUES (20, 'admin', 'eee', '33', 'eee', '33', '1', 1, '2026-10-30 16:35:03');
INSERT INTO `pet_message` VALUES (21, 'eee', 'admin', '管理员', 'eee', '33', 'j', 1, '2026-10-30 16:35:04');
INSERT INTO `pet_message` VALUES (22, 'admin', 'eee', '33', 'eee', '33', 'j', 1, '2026-10-30 16:35:04');
INSERT INTO `pet_message` VALUES (23, 'admin', 'eee', '33', 'admin', '管理员', 'sdsd', 1, '2026-11-25 08:48:57');
INSERT INTO `pet_message` VALUES (24, 'eee', 'admin', '管理员', 'admin', '管理员', 'sdsd', 0, '2026-11-25 08:48:57');
INSERT INTO `pet_message` VALUES (25, 'wwwww', 'yyyy', 'yyy', 'wwwww', 'wwwww', 'lllllll', 1, '2026-11-25 08:50:48');
INSERT INTO `pet_message` VALUES (26, 'yyyy', 'wwwww', 'wwwww', 'wwwww', 'wwwww', 'lllllll', 0, '2026-11-25 08:50:48');
INSERT INTO `pet_message` VALUES (27, 'admin', 'wwwww', 'wwwww', 'admin', '管理员', 'shazi', 1, '2026-11-25 09:05:53');
INSERT INTO `pet_message` VALUES (28, 'wwwww', 'admin', '管理员', 'admin', '管理员', 'shazi', 0, '2026-11-25 09:05:53');
INSERT INTO `pet_message` VALUES (29, 'admin', 'wwwww', 'wwwww', 'admin', '管理员', '啥子', 1, '2026-11-25 09:05:59');
INSERT INTO `pet_message` VALUES (30, 'wwwww', 'admin', '管理员', 'admin', '管理员', '啥子', 0, '2026-11-25 09:05:59');
INSERT INTO `pet_message` VALUES (31, 'admin', 'wwwww', 'wwwww', 'admin', '管理员', '傻子吧', 1, '2026-11-25 09:06:05');
INSERT INTO `pet_message` VALUES (32, 'wwwww', 'admin', '管理员', 'admin', '管理员', '傻子吧', 0, '2026-11-25 09:06:05');
INSERT INTO `pet_message` VALUES (33, 'admin', 'yyyy', 'yyy', 'admin', '管理员', '哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈', 1, '2026-11-25 09:06:31');
INSERT INTO `pet_message` VALUES (34, 'yyyy', 'admin', '管理员', 'admin', '管理员', '哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈哈', 0, '2026-11-25 09:06:31');

-- ----------------------------
-- Table structure for pet_post
-- ----------------------------
DROP TABLE IF EXISTS `pet_post`;
CREATE TABLE `pet_post`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'cat',
  `tags` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `author` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `author_name` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `created_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE,
  INDEX `idx_created`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '社区帖子' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_post
-- ----------------------------
INSERT INTO `pet_post` VALUES (1, '1', '1', 'cat', '1', 'eee', '33', '2026-10-23 16:48:21');
INSERT INTO `pet_post` VALUES (2, '测试帖', '身份校验后的真实发帖测试', 'cat', '', 'eee', '', '2026-11-16 11:14:36');
INSERT INTO `pet_post` VALUES (3, '1', '1', 'cat', '1', 'yyyy', 'yyy', '2026-11-25 08:50:11');

-- ----------------------------
-- Table structure for pet_post_comment
-- ----------------------------
DROP TABLE IF EXISTS `pet_post_comment`;
CREATE TABLE `pet_post_comment`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `post_id` bigint NOT NULL,
  `author` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `author_name` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `content` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime NULL DEFAULT NULL,
  `reply_to_id` bigint NULL DEFAULT NULL,
  `reply_to_author` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_post`(`post_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '帖子评论' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_post_comment
-- ----------------------------
INSERT INTO `pet_post_comment` VALUES (1, 1, 'rrr', '44', '1', '2026-10-23 16:48:52', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (2, 1, 'admin', '管理员', '1', '2026-10-30 16:37:18', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (3, 1, 'admin', '管理员', '1', '2026-10-30 16:37:18', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (4, 1, 'admin', '管理员', '1', '2026-10-30 16:37:19', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (5, 1, 'admin', '管理员', '22', '2026-10-30 16:41:17', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (6, 1, 'admin', '管理员', 'ss', '2026-10-30 16:46:16', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (7, 1, 'yyyy', 'yyy', 'dfgbfdff', '2026-11-25 08:48:55', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (8, 1, 'yyyy', 'yyy', 'esagsgsg', '2026-11-25 08:48:56', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (9, 1, 'yyyy', 'yyy', 'grwegsd', '2026-11-25 08:48:59', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (10, 1, 'yyyy', 'yyy', 'dfvdv', '2026-11-25 08:49:29', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (11, 1, 'yyyy', 'yyy', '11111', '2026-11-25 08:49:36', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (12, 1, 'yyyy', 'yyy', '11111111111111111111111111', '2026-11-25 08:49:39', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (13, 1, 'yyyy', 'yyy', '111111111111111111111', '2026-11-25 08:49:41', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (14, 1, 'yyyy', 'yyy', '1111111111111111111111', '2026-11-25 08:49:43', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (15, 1, 'yyyy', 'yyy', '111111111111111111111', '2026-11-25 08:49:45', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (16, 1, 'yyyy', 'yyy', '111111111111111', '2026-11-25 08:49:48', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (17, 1, 'yyyy', 'yyy', '1111111111111111111111', '2026-11-25 08:49:50', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (18, 1, 'yyyy', 'yyy', '11111111111111111111', '2026-11-25 08:49:52', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (19, 1, 'yyyy', 'yyy', '1111111111111111111111', '2026-11-25 08:49:54', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (20, 1, 'yyyy', 'yyy', '111111111111111111111', '2026-11-25 08:49:57', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (21, 3, 'yyyy', 'yyy', '11', '2026-11-25 08:50:16', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (22, 3, 'yyyy', 'yyy', '11', '2026-11-25 08:50:17', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (23, 3, 'yyyy', 'yyy', '111', '2026-11-25 08:50:19', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (24, 3, 'yyyy', 'yyy', '11111111111111111', '2026-11-25 08:50:20', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (25, 3, 'yyyy', 'yyy', '1111111111111111111', '2026-11-25 08:50:22', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (26, 3, 'yyyy', 'yyy', '111111111111111111', '2026-11-25 08:50:24', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (27, 3, 'yyyy', 'yyy', '1111111111111111111111', '2026-11-25 08:50:25', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (28, 3, 'yyyy', 'yyy', '111111111111111111111111', '2026-11-25 08:50:27', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (29, 3, 'yyyy', 'yyy', '111111111111111111111111111', '2026-11-25 08:50:29', NULL, NULL);
INSERT INTO `pet_post_comment` VALUES (30, 3, 'yyyy', 'yyy', '1111111111111', '2026-11-25 08:50:31', NULL, NULL);

-- ----------------------------
-- Table structure for pet_post_favorite
-- ----------------------------
DROP TABLE IF EXISTS `pet_post_favorite`;
CREATE TABLE `pet_post_favorite`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `post_id` bigint NOT NULL,
  `user_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_post_user`(`post_id` ASC, `user_key` ASC) USING BTREE,
  INDEX `idx_user`(`user_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '帖子收藏' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_post_favorite
-- ----------------------------

-- ----------------------------
-- Table structure for pet_post_like
-- ----------------------------
DROP TABLE IF EXISTS `pet_post_like`;
CREATE TABLE `pet_post_like`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `post_id` bigint NOT NULL,
  `user_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_post_user`(`post_id` ASC, `user_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '帖子点赞' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_post_like
-- ----------------------------
INSERT INTO `pet_post_like` VALUES (1, 1, 'admin', '2026-10-30 16:36:45');
INSERT INTO `pet_post_like` VALUES (2, 2, 'rrr', '2026-11-20 16:05:00');
INSERT INTO `pet_post_like` VALUES (3, 1, 'rrr', '2026-11-20 16:05:04');
INSERT INTO `pet_post_like` VALUES (4, 2, 'Jelee_178', '2026-11-25 08:47:01');
INSERT INTO `pet_post_like` VALUES (5, 1, 'yyyy', '2026-11-25 08:49:32');

-- ----------------------------
-- Table structure for pet_post_media
-- ----------------------------
DROP TABLE IF EXISTS `pet_post_media`;
CREATE TABLE `pet_post_media`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `post_id` bigint NOT NULL,
  `media_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `url` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `size_bytes` bigint NULL DEFAULT NULL,
  `sort_no` int NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_post`(`post_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '帖子媒体（图片/视频）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_post_media
-- ----------------------------

-- ----------------------------
-- Table structure for pet_post_report
-- ----------------------------
DROP TABLE IF EXISTS `pet_post_report`;
CREATE TABLE `pet_post_report`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `post_id` bigint NOT NULL,
  `reporter` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending',
  `created_at` datetime NULL DEFAULT NULL,
  `handled_at` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_post_reporter`(`post_id` ASC, `reporter` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '帖子举报记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_post_report
-- ----------------------------
INSERT INTO `pet_post_report` VALUES (1, 2, 'admin', 'te', 'pending', '2026-11-16 11:47:15', NULL);

-- ----------------------------
-- Table structure for pet_species
-- ----------------------------
DROP TABLE IF EXISTS `pet_species`;
CREATE TABLE `pet_species`  (
  `id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '种类ID, 如 cat/dog',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '名称',
  `emoji` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '图标',
  `color` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '主题色',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '描述',
  `hatch_cost` int NOT NULL DEFAULT 20 COMMENT '孵化所需养分',
  `sort_order` int NOT NULL DEFAULT 0 COMMENT '展示顺序',
  `created_at` bigint NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '宠物种类目录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_species
-- ----------------------------
INSERT INTO `pet_species` VALUES ('bird', '玄凤鹦鹉', '🐦', '#3ec4a8', '黄冠腮红，吹口哨高手', 20, 5, 1793985378000);
INSERT INTO `pet_species` VALUES ('cat', '布偶猫', '🐱', '#ff6fa8', '蓝眼睛小天使，黏人又温柔', 20, 1, 1793985378000);
INSERT INTO `pet_species` VALUES ('dog', '小柯基', '🐶', '#ff8a5c', '蜜桃臀小短腿，快乐源泉', 25, 2, 1793985378000);
INSERT INTO `pet_species` VALUES ('fish', '小金鱼', '🐠', '#4ab3e8', '圆肚小福星，慢悠悠摆尾', 15, 6, 1793985378000);
INSERT INTO `pet_species` VALUES ('hamster', '三线仓鼠', '🐹', '#ffb35c', '腮帮子仓库，囤粮小能手', 15, 4, 1793985378000);
INSERT INTO `pet_species` VALUES ('rabbit', '垂耳兔', '🐰', '#b98bff', '长耳软萌，安静小可爱', 20, 3, 1793985378000);

-- ----------------------------
-- Table structure for pet_task_progress
-- ----------------------------
DROP TABLE IF EXISTS `pet_task_progress`;
CREATE TABLE `pet_task_progress`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `task_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务模板ID',
  `task_date` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日期 yyyy-MM-dd',
  `completed` tinyint NOT NULL DEFAULT 0 COMMENT '是否已完成',
  `claimed` tinyint NOT NULL DEFAULT 0 COMMENT '是否领取奖励',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_task`(`user_key` ASC, `task_id` ASC, `task_date` ASC) USING BTREE,
  INDEX `idx_task_user`(`user_key` ASC, `task_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 36 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '每日任务进度' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_task_progress
-- ----------------------------
INSERT INTO `pet_task_progress` VALUES (5, 'eee', 'sign', '2026-11-07', 1, 1);
INSERT INTO `pet_task_progress` VALUES (6, 'eee', 'read', '2026-11-07', 1, 1);
INSERT INTO `pet_task_progress` VALUES (7, 'eee', 'quiz', '2026-11-07', 1, 1);
INSERT INTO `pet_task_progress` VALUES (8, 'eee', 'walk', '2026-11-07', 1, 0);
INSERT INTO `pet_task_progress` VALUES (9, 'admin', 'sign', '2026-11-11', 1, 1);
INSERT INTO `pet_task_progress` VALUES (10, 'admin', 'jump', '2026-11-11', 1, 1);
INSERT INTO `pet_task_progress` VALUES (11, 'admin', 'post', '2026-11-11', 1, 1);
INSERT INTO `pet_task_progress` VALUES (12, 'eee', 'sign', '2026-11-11', 1, 0);
INSERT INTO `pet_task_progress` VALUES (13, 'admin', 'jump', '2026-11-16', 1, 1);
INSERT INTO `pet_task_progress` VALUES (14, 'admin', 'sign', '2026-11-16', 1, 1);
INSERT INTO `pet_task_progress` VALUES (15, 'admin', 'sign', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (16, 'rrr', 'sign', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (17, 'rrr', 'read', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (18, 'rrr', 'quiz', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (19, 'rrr', 'walk', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (20, 'rrr', 'jump', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (21, 'rrr', 'like', '2026-11-20', 1, 1);
INSERT INTO `pet_task_progress` VALUES (25, 'Jelee_178', 'like', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (26, 'admin', 'sign', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (27, 'admin', 'read', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (28, 'Jelee_178', 'sign', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (29, 'Jelee_178', 'jump', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (30, 'yyyy', 'like', '2026-11-25', 1, 0);
INSERT INTO `pet_task_progress` VALUES (31, 'yyyy', 'post', '2026-11-25', 1, 0);
INSERT INTO `pet_task_progress` VALUES (32, 'Abc', 'sign', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (33, 'Abc', 'read', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (34, 'Abc', 'quiz', '2026-11-25', 1, 1);
INSERT INTO `pet_task_progress` VALUES (35, 'Abc', 'walk', '2026-11-25', 1, 1);

-- ----------------------------
-- Table structure for pet_user_resource
-- ----------------------------
DROP TABLE IF EXISTS `pet_user_resource`;
CREATE TABLE `pet_user_resource`  (
  `user_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户标识(用户名)',
  `nutrients` int NOT NULL DEFAULT 0 COMMENT '养分',
  `food` int NOT NULL DEFAULT 0 COMMENT '食物',
  `updated_at` bigint NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`user_key`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户养成资源' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pet_user_resource
-- ----------------------------
INSERT INTO `pet_user_resource` VALUES ('Abc', 7, 0, 1795567867224);
INSERT INTO `pet_user_resource` VALUES ('admin', 40, 4, 1797219317124);
INSERT INTO `pet_user_resource` VALUES ('eee', 23, 2, 1795160778472);
INSERT INTO `pet_user_resource` VALUES ('Jelee_178', 16, 1, 1795567740172);
INSERT INTO `pet_user_resource` VALUES ('rrr', 2, 1, 1795162053929);
INSERT INTO `pet_user_resource` VALUES ('wwwww', 0, 0, 1795567756557);
INSERT INTO `pet_user_resource` VALUES ('yyyy', 0, 0, 1795567759378);

SET FOREIGN_KEY_CHECKS = 1;
