package com.devops.taskapi;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.UUID;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
public class RequestLoggingFilter extends OncePerRequestFilter {
    private static final Logger LOG = LoggerFactory.getLogger(RequestLoggingFilter.class);
    private static final Pattern SAFE_ID = Pattern.compile("[a-zA-Z0-9-]{1,64}");

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        String raw = req.getHeader("X-Request-Id");
        String rid = raw != null && SAFE_ID.matcher(raw).matches() ? raw : UUID.randomUUID().toString();
        String method = req.getMethod().replaceAll("[\r\n]", "_");
        String uri = req.getRequestURI().replaceAll("[\r\n]", "_");
        MDC.put("request_id", rid);
        res.setHeader("X-Request-Id", rid);
        long start = System.currentTimeMillis();
        try {
            LOG.info("Incoming {} {}", method, uri);
            chain.doFilter(req, res);
        } finally {
            LOG.info("Completed {} {} status={} duration_ms={}",
                    method, uri, res.getStatus(), System.currentTimeMillis() - start);
            MDC.remove("request_id");
        }
    }
}
