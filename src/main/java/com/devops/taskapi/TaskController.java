package com.devops.taskapi;

import jakarta.validation.Valid;
import java.net.URI;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/tasks")
public class TaskController {
    private final Map<Long, Task> store = new ConcurrentHashMap<>();
    private final AtomicLong seq = new AtomicLong(0);

    @GetMapping
    public List<Task> list() {
        return store.values().stream().sorted(Comparator.comparing(Task::id)).toList();
    }

    @GetMapping("/{id}")
    public Task get(@PathVariable Long id) {
        return requireTask(id);
    }

    @PostMapping
    public ResponseEntity<Task> create(@Valid @RequestBody Task.Request req) {
        long id = seq.incrementAndGet();
        Task task = new Task(id, req.title().trim(), req.description(), req.resolvedStatus(), Instant.now());
        store.put(id, task);
        return ResponseEntity.created(URI.create("/tasks/" + id)).body(task);
    }

    @PutMapping("/{id}")
    public Task update(@PathVariable Long id, @Valid @RequestBody Task.Request req) {
        Task old = requireTask(id);
        Task updated = new Task(id, req.title().trim(), req.description(), req.resolvedStatus(), old.createdAt());
        store.put(id, updated);
        return updated;
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        requireTask(id);
        store.remove(id);
    }

    private Task requireTask(Long id) {
        Task task = store.get(id);
        if (task == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Task not found: " + id);
        }
        return task;
    }
}
