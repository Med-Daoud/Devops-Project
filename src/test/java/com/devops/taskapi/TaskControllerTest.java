package com.devops.taskapi;

import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.actuate.observability.AutoConfigureObservability;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

@SpringBootTest
@AutoConfigureMockMvc
@AutoConfigureObservability
class TaskControllerTest {
    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper mapper;

    @Test
    void healthAndMetricsEndpointsRespond() throws Exception {
        mvc.perform(get("/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("UP"));

        mvc.perform(get("/metrics"))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("http_server_requests_seconds_count")));
    }

    @Test
    void fullTaskCrudLifecycleWorks() throws Exception {
        String createBody = """
                {"title":"Write CI pipeline","description":"Add GitHub Actions workflow"}
                """;
        MvcResult created = mvc.perform(post("/tasks")
                        .header("X-Request-Id", "req-test-123")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(createBody))
                .andExpect(status().isCreated())
                .andExpect(header().string("X-Request-Id", "req-test-123"))
                .andExpect(header().exists("Location"))
                .andExpect(jsonPath("$.title").value("Write CI pipeline"))
                .andExpect(jsonPath("$.status").value("TODO"))
                .andReturn();

        JsonNode node = mapper.readTree(created.getResponse().getContentAsString());
        long id = node.get("id").asLong();

        mvc.perform(get("/tasks"))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("Write CI pipeline")));

        mvc.perform(get("/tasks/" + id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(id));

        String updateBody = """
                {"title":"CI pipeline done","description":"Verified","status":"DONE"}
                """;
        mvc.perform(put("/tasks/" + id)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(updateBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("CI pipeline done"))
                .andExpect(jsonPath("$.status").value("DONE"));

        mvc.perform(delete("/tasks/" + id))
                .andExpect(status().isNoContent());

        mvc.perform(get("/tasks/" + id))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404));
    }

    @Test
    void validationAndErrorHandlingReturnExpectedStatuses() throws Exception {
        mvc.perform(post("/tasks")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"\",\"status\":\"INVALID\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));

        mvc.perform(get("/tasks/not-a-number"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));

        mvc.perform(put("/tasks/999999")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"Missing\"}"))
                .andExpect(status().isNotFound());

        mvc.perform(delete("/tasks/999999"))
                .andExpect(status().isNotFound());

        mvc.perform(get("/tasks")
                        .header("X-Request-Id", "bad\r\nid\ninjection"))
                .andExpect(status().isOk())
                .andExpect(header().exists("X-Request-Id"));
    }
}
