package edu.sm.blockcoding.dto;

import lombok.Data;
import java.util.List;

@Data
public class PostDTO {
    private String id;
    private AuthorDTO author;
    private String content;
    private String image;
    private String timestamp;
    private int likes;
    private int comments;
    private int commentCount;
    private int shares;
    private List<String> tags;
    private boolean liked;
    private boolean bookmarked;
    
    // JSP EL 호환성을 위한 명시적 getter
    public boolean isLiked() {
        return liked;
    }
    
    public boolean isBookmarked() {
        return bookmarked;
    }
}

