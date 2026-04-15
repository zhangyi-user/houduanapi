package com.library.repository;

import com.library.entity.Book;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface BookRepository extends JpaRepository<Book, Long> {
    Optional<Book> findByIsbn(String isbn);
    
    List<Book> findByNameContainingOrAuthorContainingOrIsbnContaining(
            String name, String author, String isbn);
    
    @Query("SELECT b FROM Book b WHERE b.category = :category")
    List<Book> findByCategory(@Param("category") String category);
    
    @Query("SELECT b FROM Book b WHERE b.availableCount > 0")
    List<Book> findAvailableBooks();
    
    boolean existsByIsbn(String isbn);
}
