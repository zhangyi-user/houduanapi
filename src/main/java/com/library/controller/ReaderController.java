package com.library.controller;

import com.library.common.Result;
import com.library.entity.Reader;
import com.library.service.ReaderService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/readers")
@CrossOrigin
public class ReaderController {
    
    @Autowired
    private ReaderService readerService;
    
    @PostMapping
    public Result<Reader> save(@Validated @RequestBody Reader reader) {
        try {
            Reader saved = readerService.save(reader);
            return Result.success("添加成功", saved);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @PutMapping("/{id}")
    public Result<Reader> update(@PathVariable Long id, @Validated @RequestBody Reader reader) {
        try {
            Reader updated = readerService.update(id, reader);
            return Result.success("更新成功", updated);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        try {
            readerService.delete(id);
            return Result.success("删除成功", null);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @GetMapping("/{id}")
    public Result<Reader> findById(@PathVariable Long id) {
        return readerService.findById(id)
                .map(reader -> Result.success("查询成功", reader))
                .orElse(Result.error("读者不存在"));
    }
    
    @GetMapping("/number/{readerNumber}")
    public Result<Reader> findByReaderNumber(@PathVariable String readerNumber) {
        return readerService.findByReaderNumber(readerNumber)
                .map(reader -> Result.success("查询成功", reader))
                .orElse(Result.error("读者不存在"));
    }
    
    @GetMapping
    public Result<Page<Reader>> findAll(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {
        Sort sort = sortDir.equalsIgnoreCase("asc") 
                ? Sort.by(sortBy).ascending() 
                : Sort.by(sortBy).descending();
        Pageable pageable = PageRequest.of(page, size, sort);
        Page<Reader> readers = readerService.findAll(pageable);
        return Result.success(readers);
    }
    
    @GetMapping("/search")
    public Result<List<Reader>> search(@RequestParam String keyword) {
        List<Reader> readers = readerService.search(keyword);
        return Result.success(readers);
    }
    
    @GetMapping("/status/{status}")
    public Result<List<Reader>> findByStatus(@PathVariable Integer status) {
        List<Reader> readers = readerService.findByStatus(status);
        return Result.success(readers);
    }
}
