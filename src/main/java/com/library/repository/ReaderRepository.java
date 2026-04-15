package com.library.repository;

import com.library.entity.Reader;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ReaderRepository extends JpaRepository<Reader, Long> {
    Optional<Reader> findByReaderNumber(String readerNumber);
    
    List<Reader> findByNameContaining(String name);
    
    @Query("SELECT r FROM Reader r WHERE r.status = :status")
    List<Reader> findByStatus(@Param("status") Integer status);
    
    boolean existsByReaderNumber(String readerNumber);
}
