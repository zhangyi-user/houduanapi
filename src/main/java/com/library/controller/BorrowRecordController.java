package com.library.controller;

import com.library.common.Result;
import com.library.entity.BorrowRecord;
import com.library.service.BorrowRecordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/borrow")
@CrossOrigin
public class BorrowRecordController {
    
    @Autowired
    private BorrowRecordService borrowRecordService;
    
    @PostMapping
    public Result<BorrowRecord> borrow(@RequestBody Map<String, Object> params) {
        try {
            Long bookId = Long.valueOf(params.get("bookId").toString());
            Long readerId = Long.valueOf(params.get("readerId").toString());
            String remark = params.get("remark") != null ? params.get("remark").toString() : null;
            
            BorrowRecord record = borrowRecordService.borrow(bookId, readerId, remark);
            return Result.success("借阅成功", record);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @PutMapping("/return/{id}")
    public Result<BorrowRecord> returnBook(@PathVariable Long id, 
            @RequestBody Map<String, Object> params) {
        try {
            String remark = params.get("remark") != null ? params.get("remark").toString() : null;
            BorrowRecord record = borrowRecordService.returnBook(id, remark);
            return Result.success("归还成功", record);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @GetMapping("/{id}")
    public Result<BorrowRecord> findById(@PathVariable Long id) {
        return borrowRecordService.findById(id)
                .map(record -> Result.success("查询成功", record))
                .orElse(Result.error("借阅记录不存在"));
    }
    
    @GetMapping
    public Result<Page<BorrowRecord>> findAll(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {
        Sort sort = sortDir.equalsIgnoreCase("asc") 
                ? Sort.by(sortBy).ascending() 
                : Sort.by(sortBy).descending();
        Pageable pageable = PageRequest.of(page, size, sort);
        Page<BorrowRecord> records = borrowRecordService.findAll(pageable);
        return Result.success(records);
    }
    
    @GetMapping("/reader/{readerId}")
    public Result<List<BorrowRecord>> findByReaderId(@PathVariable Long readerId) {
        List<BorrowRecord> records = borrowRecordService.findByReaderId(readerId);
        return Result.success(records);
    }
    
    @GetMapping("/book/{bookId}")
    public Result<List<BorrowRecord>> findByBookId(@PathVariable Long bookId) {
        List<BorrowRecord> records = borrowRecordService.findByBookId(bookId);
        return Result.success(records);
    }
    
    @GetMapping("/status/{status}")
    public Result<List<BorrowRecord>> findByStatus(@PathVariable Integer status) {
        List<BorrowRecord> records = borrowRecordService.findByStatus(status);
        return Result.success(records);
    }
    
    @GetMapping("/reader/{readerId}/unreturned")
    public Result<List<BorrowRecord>> findUnreturnedByReaderId(@PathVariable Long readerId) {
        List<BorrowRecord> records = borrowRecordService.findUnreturnedByReaderId(readerId);
        return Result.success(records);
    }
    
    @GetMapping("/overdue")
    public Result<List<BorrowRecord>> findOverdue() {
        List<BorrowRecord> records = borrowRecordService.findOverdueRecords();
        return Result.success(records);
    }
    
    @GetMapping("/reader/{readerId}/count")
    public Result<Long> countUnreturned(@PathVariable Long readerId) {
        long count = borrowRecordService.countUnreturnedByReaderId(readerId);
        return Result.success(count);
    }
}
