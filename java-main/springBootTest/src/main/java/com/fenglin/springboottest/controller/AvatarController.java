package com.fenglin.springboottest.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.fenglin.springboottest.auth.CurrentUser;
import com.fenglin.springboottest.entity.AppUser;
import com.fenglin.springboottest.exception.AuthException;
import com.fenglin.springboottest.mapper.AppUserMapper;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * 头像接口。
 *
 * POST /api/auth/avatar   multipart file -> 保存到 &lt;upload.root&gt;/avatars/，返回可访问 URL。
 *                         只落盘不写库，前端选中后再经 /api/auth/profile 落库（取消选择不留痕）。
 * GET  /api/auth/avatars?users=a,b -> 批量返回他人头像值，供帖子 / 好友 / 评论里的头像展示。
 *
 * 静态资源：WebResourceConfig 已把 /uploads/** 映射到 uploadRoot，avatars 子目录无需额外配置。
 */
@RestController
@RequestMapping("/api/auth")
public class AvatarController {

    /** 头像单张上限 5MB（帖子媒体是 60MB，头像单独收紧） */
    private static final long MAX_BYTES = 5L * 1024 * 1024;

    private static final Map<String, String> EXT_BY_CONTENT_TYPE = Map.of(
            "image/png", "png",
            "image/jpeg", "jpg",
            "image/gif", "gif",
            "image/webp", "webp"
    );

    private final AppUserMapper userMapper;

    @Value("${post.upload.root:uploads}")
    private String uploadRoot;

    public AvatarController(AppUserMapper userMapper) {
        this.userMapper = userMapper;
    }

    /** 上传自定义头像，返回 { ok, url } */
    @PostMapping("/avatar")
    public Map<String, Object> upload(@RequestParam("file") MultipartFile file,
                                      HttpServletRequest request) {
        CurrentUser.require(request);
        if (file == null || file.isEmpty()) {
            throw new AuthException("avatar", "请选择一张图片");
        }
        if (file.getSize() > MAX_BYTES) {
            throw new AuthException("avatar", "图片不能超过 5MB");
        }

        String ext = EXT_BY_CONTENT_TYPE.get(String.valueOf(file.getContentType()).toLowerCase());
        if (ext == null) {
            // 部分浏览器/裁剪后的 Blob 不带 contentType，按原始文件名后缀兜底
            String original = String.valueOf(file.getOriginalFilename()).toLowerCase();
            for (String e : List.of("png", "jpg", "jpeg", "gif", "webp")) {
                if (original.endsWith("." + e)) {
                    ext = e.equals("jpeg") ? "jpg" : e;
                    break;
                }
            }
        }
        if (ext == null) {
            throw new AuthException("avatar", "仅支持 PNG / JPG / GIF / WebP 图片");
        }

        try {
            Path dir = Paths.get(uploadRoot, "avatars").toAbsolutePath().normalize();
            Files.createDirectories(dir);
            String stored = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            Path target = dir.resolve(stored).normalize();
            if (!target.startsWith(dir)) {
                throw new AuthException("avatar", "非法文件路径");
            }
            try (var in = file.getInputStream()) {
                Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
            }
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("ok", true);
            m.put("url", "/uploads/avatars/" + stored);
            return m;
        } catch (IOException e) {
            throw new AuthException("avatar", "图片保存失败，请稍后再试", 500);
        }
    }

    /**
     * 批量查询用户头像：{ ok, avatars: { username: "preset:cat" | "/uploads/..." | null } }
     * 公开的只读信息（不含邮箱/生日），最多 100 个用户名，避免被当成分页接口刷。
     */
    @GetMapping("/avatars")
    public Map<String, Object> avatars(@RequestParam(name = "users", required = false) String users) {
        Map<String, String> avatars = new LinkedHashMap<>();
        if (users != null && !users.isBlank()) {
            List<String> names = Arrays.stream(users.split(","))
                    .map(String::trim)
                    .filter(s -> !s.isEmpty() && s.length() <= 20)
                    .distinct()
                    .limit(100)
                    .toList();
            if (!names.isEmpty()) {
                QueryWrapper<AppUser> qw = new QueryWrapper<>();
                qw.select("username", "avatar").in("username", names);
                for (AppUser u : userMapper.selectList(qw)) {
                    avatars.put(u.getUsername(), u.getAvatar());
                }
            }
        }
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("ok", true);
        m.put("avatars", avatars);
        return m;
    }
}
