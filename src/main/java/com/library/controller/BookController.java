package com.library.controller;

import com.library.common.Result;
import com.library.entity.Book;
import com.library.service.BookService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/books")
@CrossOrigin
public class BookController {
    
    @Autowired
    private BookService bookService;
    
    @PostMapping
    public Result<Book> save(@Validated @RequestBody Book book) {
        try {
            Book saved = bookService.save(book);
            return Result.success("添加成功", saved);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @PutMapping("/{id}")
    public Result<Book> update(@PathVariable Long id, @Validated @RequestBody Book book) {
        try {
            Book updated = bookService.update(id, book);
            return Result.success("更新成功", updated);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        try {
            bookService.delete(id);
            return Result.success("删除成功", null);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    @GetMapping("/{id}")
    public Result<Book> findById(@PathVariable Long id) {
        return bookService.findById(id)
                .map(book -> Result.success("查询成功", book))
                .orElse(Result.error("图书不存在"));
    }
    
    @GetMapping
    public Result<Page<Book>> findAll(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {
        Sort sort = sortDir.equalsIgnoreCase("asc") 
                ? Sort.by(sortBy).ascending() 
                : Sort.by(sortBy).descending();
        Pageable pageable = PageRequest.of(page, size, sort);
        Page<Book> books = bookService.findAll(pageable);
        return Result.success(books);
    }
    
    @GetMapping("/search")
    public Result<List<Book>> search(@RequestParam String keyword) {
        List<Book> books = bookService.search(keyword);
        return Result.success(books);
    }
    
    @GetMapping("/category/{category}")
    public Result<List<Book>> findByCategory(@PathVariable String category) {
        List<Book> books = bookService.findByCategory(category);
        return Result.success(books);
    }
    
    @GetMapping("/available")
    public Result<List<Book>> findAvailable() {
        List<Book> books = bookService.findAvailableBooks();
        return Result.success(books);
    }
}
