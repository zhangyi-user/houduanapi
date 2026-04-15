package com.library.controller;

import com.library.common.Result;
import com.library.entity.BorrowRecord;
import com.library.entity.Book;
import com.library.entity.Reader;
import com.library.repository.BorrowRecordRepository;
import com.library.repository.BookRepository;
import com.library.repository.ReaderRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/statistics")
@CrossOrigin
public class StatisticsController {
    
    @Autowired
    private BookRepository bookRepository;
    
    @Autowired
    private ReaderRepository readerRepository;
    
    @Autowired
    private BorrowRecordRepository borrowRecordRepository;
    
    @GetMapping("/overview")
    public Result<Map<String, Object>> getOverview() {
        Map<String, Object> overview = new HashMap<>();
        
        long totalBooks = bookRepository.count();
        long availableBooks = bookRepository.findAvailableBooks().size();
        long totalReaders = readerRepository.count();
        long activeReaders = readerRepository.findByStatus(1).size();
        long totalBorrows = borrowRecordRepository.count();
        long unreturnedBorrows = borrowRecordRepository.findByStatus(0).size();
        long overdueBorrows = borrowRecordRepository.findOverdueRecords(LocalDateTime.now()).size();
        
        overview.put("totalBooks", totalBooks);
        overview.put("availableBooks", availableBooks);
        overview.put("totalReaders", totalReaders);
        overview.put("activeReaders", activeReaders);
        overview.put("totalBorrows", totalBorrows);
        overview.put("unreturnedBorrows", unreturnedBorrows);
        overview.put("overdueBorrows", overdueBorrows);
        
        return Result.success(overview);
    }
    
    @GetMapping("/books/popular")
    public Result<List<Map<String, Object>>> getPopularBooks(@RequestParam(defaultValue = "10") int limit) {
        List<BorrowRecord> allRecords = borrowRecordRepository.findAll();
        
        Map<Long, Long> bookCount = allRecords.stream()
                .collect(Collectors.groupingBy(BorrowRecord::getBookId, Collectors.counting()));
        
        List<Map<String, Object>> popularBooks = bookCount.entrySet().stream()
                .sorted(Map.Entry.<Long, Long>comparingByValue().reversed())
                .limit(limit)
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("bookId", entry.getKey());
                    map.put("borrowCount", entry.getValue());
                    bookRepository.findById(entry.getKey()).ifPresent(book -> 
                        map.put("bookName", book.getName()));
                    return map;
                })
                .collect(Collectors.toList());
        
        return Result.success(popularBooks);
    }
    
    @GetMapping("/readers/active")
    public Result<List<Map<String, Object>>> getActiveReaders(@RequestParam(defaultValue = "10") int limit) {
        List<BorrowRecord> allRecords = borrowRecordRepository.findAll();
        
        Map<Long, Long> readerCount = allRecords.stream()
                .collect(Collectors.groupingBy(BorrowRecord::getReaderId, Collectors.counting()));
        
        List<Map<String, Object>> activeReaders = readerCount.entrySet().stream()
                .sorted(Map.Entry.<Long, Long>comparingByValue().reversed())
                .limit(limit)
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("readerId", entry.getKey());
                    map.put("borrowCount", entry.getValue());
                    readerRepository.findById(entry.getKey()).ifPresent(reader -> 
                        map.put("readerName", reader.getName()));
                    return map;
                })
                .collect(Collectors.toList());
        
        return Result.success(activeReaders);
    }
    
    @GetMapping("/borrows/monthly")
    public Result<List<Map<String, Object>>> getMonthlyBorrows() {
        List<BorrowRecord> allRecords = borrowRecordRepository.findAll();
        
        Map<String, Long> monthlyCount = allRecords.stream()
                .filter(r -> r.getBorrowDate() != null)
                .collect(Collectors.groupingBy(
                        r -> r.getBorrowDate().getYear() + "-" + String.format("%02d", r.getBorrowDate().getMonthValue()),
                        Collectors.counting()));
        
        List<Map<String, Object>> result = monthlyCount.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("month", entry.getKey());
                    map.put("count", entry.getValue());
                    return map;
                })
                .collect(Collectors.toList());
        
        return Result.success(result);
    }
    
    @GetMapping("/category/distribution")
    public Result<List<Map<String, Object>>> getCategoryDistribution() {
        List<Book> allBooks = bookRepository.findAll();
        
        Map<String, Long> categoryCount = allBooks.stream()
                .filter(b -> b.getCategory() != null && !b.getCategory().isEmpty())
                .collect(Collectors.groupingBy(Book::getCategory, Collectors.counting()));
        
        List<Map<String, Object>> result = categoryCount.entrySet().stream()
                .map(entry -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("category", entry.getKey());
                    map.put("count", entry.getValue());
                    return map;
                })
                .collect(Collectors.toList());
        
        return Result.success(result);
    }
}
