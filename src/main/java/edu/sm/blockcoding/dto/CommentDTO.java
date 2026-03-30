package edu.sm.blockcoding.dto;

import lombok.Data;
import java.util.List;

@Data
public class CommentDTO {
    private String id;
    private AuthorDTO author;
    private String content;
    private String timestamp;
    private int likes;
    private boolean liked;
    private List<CommentDTO> replies;
    
    // JSP EL 호환성을 위한 명시적 getter
    public boolean isLiked() {
        return liked;
    }
}

