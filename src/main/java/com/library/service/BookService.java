package com.library.service;

import com.library.entity.Book;
import com.library.repository.BookRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class BookService {
    
    @Autowired
    private BookRepository bookRepository;
    
    @Transactional
    public Book save(Book book) {
        if (bookRepository.existsByIsbn(book.getIsbn())) {
            throw new RuntimeException("ISBN已存在");
        }
        book.setAvailableCount(book.getTotalCount());
        return bookRepository.save(book);
    }
    
    @Transactional
    public Book update(Long id, Book book) {
        Book existing = bookRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("图书不存在"));
        
        if (!existing.getIsbn().equals(book.getIsbn()) 
                && bookRepository.existsByIsbn(book.getIsbn())) {
            throw new RuntimeException("ISBN已存在");
        }
        
        int diff = book.getTotalCount() - existing.getTotalCount();
        existing.setName(book.getName());
        existing.setAuthor(book.getAuthor());
        existing.setIsbn(book.getIsbn());
        existing.setPublisher(book.getPublisher());
        existing.setPublishDate(book.getPublishDate());
        existing.setPrice(book.getPrice());
        existing.setTotalCount(book.getTotalCount());
        existing.setAvailableCount(existing.getAvailableCount() + diff);
        existing.setDescription(book.getDescription());
        existing.setCategory(book.getCategory());
        
        return bookRepository.save(existing);
    }
    
    public void delete(Long id) {
        bookRepository.deleteById(id);
    }
    
    public Optional<Book> findById(Long id) {
        return bookRepository.findById(id);
    }
    
    public Page<Book> findAll(Pageable pageable) {
        return bookRepository.findAll(pageable);
    }
    
    public List<Book> search(String keyword) {
        return bookRepository.findByNameContainingOrAuthorContainingOrIsbnContaining(
                keyword, keyword, keyword);
    }
    
    public List<Book> findByCategory(String category) {
        return bookRepository.findByCategory(category);
    }
    
    public List<Book> findAvailableBooks() {
        return bookRepository.findAvailableBooks();
    }
    
    @Transactional
    public boolean decreaseAvailable(Long bookId) {
        Book book = bookRepository.findById(bookId)
                .orElseThrow(() -> new RuntimeException("图书不存在"));
        if (book.getAvailableCount() <= 0) {
            throw new RuntimeException("图书已全部借出");
        }
        book.setAvailableCount(book.getAvailableCount() - 1);
        bookRepository.save(book);
        return true;
    }
    
    @Transactional
    public boolean increaseAvailable(Long bookId) {
        Book book = bookRepository.findById(bookId)
                .orElseThrow(() -> new RuntimeException("图书不存在"));
        if (book.getAvailableCount() >= book.getTotalCount()) {
            throw new RuntimeException("图书库存异常");
        }
        book.setAvailableCount(book.getAvailableCount() + 1);
        bookRepository.save(book);
        return true;
    }
}
