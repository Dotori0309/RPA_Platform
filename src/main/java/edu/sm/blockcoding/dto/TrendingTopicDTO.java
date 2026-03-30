package edu.sm.blockcoding.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class TrendingTopicDTO {
    private String name;
    private int posts;
    private String trend;
}



