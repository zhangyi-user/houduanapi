package com.library.repository;

import com.library.entity.BorrowRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface BorrowRecordRepository extends JpaRepository<BorrowRecord, Long> {
    
    List<BorrowRecord> findByReaderId(Long readerId);
    
    List<BorrowRecord> findByBookId(Long bookId);
    
    List<BorrowRecord> findByStatus(Integer status);
    
    @Query("SELECT br FROM BorrowRecord br WHERE br.readerId = :readerId AND br.status = :status")
    List<BorrowRecord> findByReaderIdAndStatus(@Param("readerId") Long readerId, @Param("status") Integer status);
    
    @Query("SELECT br FROM BorrowRecord br WHERE br.bookId = :bookId AND br.status = 0")
    List<BorrowRecord> findUnreturnedByBookId(@Param("bookId") Long bookId);
    
    @Query("SELECT br FROM BorrowRecord br WHERE br.dueDate < :date AND br.status = 0")
    List<BorrowRecord> findOverdueRecords(@Param("date") LocalDateTime date);
    
    @Query("SELECT COUNT(br) FROM BorrowRecord br WHERE br.readerId = :readerId AND br.status = 0")
    Long countUnreturnedByReaderId(@Param("readerId") Long readerId);
    
    Optional<BorrowRecord> findByIdAndStatus(Long id, Integer status);
}
