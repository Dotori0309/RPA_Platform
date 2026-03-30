package edu.sm.blockcoding.dto;

import lombok.Data;

@Data
public class UserDTO {
    private String name;
    private String username;
    private String avatar;
    private String badge;
    private String bio;
    private String location;
    private String website;
    private String websiteDisplay;
    private String joinDate;
    private int postCount;
    private String followers;
    private String totalLikes;
    private boolean following;
    
    // JSP EL 호환성을 위한 명시적 getter
    public boolean isFollowing() {
        return following;
    }
}

