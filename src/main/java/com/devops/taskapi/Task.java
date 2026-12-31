package com.devops.taskapi;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.Instant;

public record Task(Long id, String title, String description, String status, Instant createdAt) {
    public record Request(
            @NotBlank @Size(max = 100) String title,
            @Size(max = 500) String description,
            @Pattern(regexp = "TODO|IN_PROGRESS|DONE") String status) {
        public String resolvedStatus() {
            return status == null ? "TODO" : status;
        }
    }
}
