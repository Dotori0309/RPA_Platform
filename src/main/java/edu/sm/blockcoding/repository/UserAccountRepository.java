package edu.sm.blockcoding.repository;

import edu.sm.blockcoding.dto.UserAccountDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

@Repository
public class UserAccountRepository {

    private final JdbcTemplate jdbcTemplate;

    public UserAccountRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<UserAccountDTO> userRowMapper = new RowMapper<UserAccountDTO>() {
        @Override
        public UserAccountDTO mapRow(ResultSet rs, int rowNum) throws SQLException {
            UserAccountDTO user = new UserAccountDTO();
            user.setUserId(rs.getLong("user_id"));
            user.setEmail(rs.getString("email"));
            user.setPasswordHash(rs.getString("password_hash"));
            user.setDisplayName(rs.getString("display_name"));
            user.setRole(rs.getString("role") != null ? rs.getString("role") : "USER");
            user.setPlan(rs.getString("plan") != null ? rs.getString("plan") : "FREE");
            user.setBio(rs.getString("bio"));
            user.setAvatarUrl(rs.getString("avatar_url"));
            user.setWebsite(rs.getString("website"));
            user.setLocation(rs.getString("location"));
            user.setUsername(rs.getString("username"));
            user.setTotalSales(rs.getDouble("total_sales"));
            user.setTemplateCount(rs.getInt("template_count"));

            Timestamp ts = rs.getTimestamp("created_at");
            if (ts != null) {
                user.setCreatedAt(ts.toLocalDateTime());
            }
            
            Timestamp updatedTs = rs.getTimestamp("updated_at");
            if (updatedTs != null) {
                user.setUpdatedAt(updatedTs.toLocalDateTime());
            }

            return user;
        }
    };

    public Optional<UserAccountDTO> findByEmail(String email) {
        String sql =
                "SELECT user_id, email, password_hash, display_name, role, plan, " +
                "bio, avatar_url, website, location, username, total_sales, template_count, " +
                "created_at, updated_at " +
                "FROM app_user WHERE email = ?";
        List<UserAccountDTO> result = jdbcTemplate.query(sql, userRowMapper, email);
        return result.stream().findFirst();
    }

    public Optional<UserAccountDTO> findById(Long userId) {
        String sql =
                "SELECT user_id, email, password_hash, display_name, role, plan, " +
                "bio, avatar_url, website, location, username, total_sales, template_count, " +
                "created_at, updated_at " +
                "FROM app_user WHERE user_id = ?";
        List<UserAccountDTO> result = jdbcTemplate.query(sql, userRowMapper, userId);
        return result.stream().findFirst();
    }

    public Optional<UserAccountDTO> findByUsername(String username) {
        String sql =
                "SELECT user_id, email, password_hash, display_name, role, plan, " +
                "bio, avatar_url, website, location, username, total_sales, template_count, " +
                "created_at, updated_at " +
                "FROM app_user WHERE username = ?";
        List<UserAccountDTO> result = jdbcTemplate.query(sql, userRowMapper, username);
        return result.stream().findFirst();
    }

    public int updateProfile(Long userId, String bio, String avatarUrl, String website, String location, String username) {
        String sql = "UPDATE app_user SET " +
                "bio = ?, avatar_url = ?, website = ?, location = ?, username = ?, updated_at = NOW() " +
                "WHERE user_id = ?";
        return jdbcTemplate.update(sql, bio, avatarUrl, website, location, username, userId);
    }

    public int insert(UserAccountDTO user) {
        String sql = "INSERT INTO app_user " +
                " (email, password_hash, display_name, username, created_at) " +
                " VALUES (?, ?, ?, ?, NOW())";

        return jdbcTemplate.update(
                sql,
                user.getEmail(),
                user.getPasswordHash(),
                user.getDisplayName(),
                user.getUsername()
        );
    }
    
    /**
     * 여러 사용자 ID로 일괄 조회 (N+1 쿼리 방지)
     */
    public List<UserAccountDTO> findByIds(List<Long> userIds) {
        if (userIds == null || userIds.isEmpty()) {
            return new java.util.ArrayList<>();
        }
        
        String placeholders = userIds.stream().map(id -> "?").collect(java.util.stream.Collectors.joining(","));
        String sql = "SELECT user_id, email, password_hash, display_name, role, plan, " +
                "bio, avatar_url, website, location, username, total_sales, template_count, " +
                "created_at, updated_at " +
                "FROM app_user WHERE user_id IN (" + placeholders + ")";
        
        return jdbcTemplate.query(sql, userRowMapper, userIds.toArray());
    }
}
