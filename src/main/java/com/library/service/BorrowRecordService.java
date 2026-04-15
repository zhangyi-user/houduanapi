package com.library.service;

import com.library.entity.BorrowRecord;
import com.library.entity.Reader;
import com.library.repository.BorrowRecordRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class BorrowRecordService {
    
    @Autowired
    private BorrowRecordRepository borrowRecordRepository;
    
    @Autowired
    private BookService bookService;
    
    @Autowired
    private ReaderService readerService;
    
    private static final int DEFAULT_BORROW_DAYS = 30;
    
    @Transactional
    public BorrowRecord borrow(Long bookId, Long readerId, String remark) {
        Reader reader = readerService.findById(readerId)
                .orElseThrow(() -> new RuntimeException("读者不存在"));
        
        if (reader.getStatus() != 1) {
            throw new RuntimeException("读者状态异常，无法借书");
        }
        
        Long unreturnedCount = borrowRecordRepository.countUnreturnedByReaderId(readerId);
        if (unreturnedCount >= reader.getMaxBorrowCount()) {
            throw new RuntimeException("已达到最大借阅数量");
        }
        
        bookService.decreaseAvailable(bookId);
        
        BorrowRecord record = new BorrowRecord();
        record.setBookId(bookId);
        record.setReaderId(readerId);
        record.setBorrowDate(LocalDateTime.now());
        record.setDueDate(LocalDateTime.now().plusDays(DEFAULT_BORROW_DAYS));
        record.setStatus(0);
        record.setRemark(remark);
        
        return borrowRecordRepository.save(record);
    }
    
    @Transactional
    public BorrowRecord returnBook(Long recordId, String remark) {
        BorrowRecord record = borrowRecordRepository.findById(recordId)
                .orElseThrow(() -> new RuntimeException("借阅记录不存在"));
        
        if (record.getStatus() != 0) {
            throw new RuntimeException("该图书已归还");
        }
        
        record.setReturnDate(LocalDateTime.now());
        record.setStatus(1);
        record.setRemark(remark);
        
        bookService.increaseAvailable(record.getBookId());
        
        return borrowRecordRepository.save(record);
    }
    
    public Optional<BorrowRecord> findById(Long id) {
        return borrowRecordRepository.findById(id);
    }
    
    public List<BorrowRecord> findByReaderId(Long readerId) {
        return borrowRecordRepository.findByReaderId(readerId);
    }
    
    public List<BorrowRecord> findByBookId(Long bookId) {
        return borrowRecordRepository.findByBookId(bookId);
    }
    
    public Page<BorrowRecord> findAll(Pageable pageable) {
        return borrowRecordRepository.findAll(pageable);
    }
    
    public List<BorrowRecord> findByStatus(Integer status) {
        return borrowRecordRepository.findByStatus(status);
    }
    
    public List<BorrowRecord> findUnreturnedByReaderId(Long readerId) {
        return borrowRecordRepository.findByReaderIdAndStatus(readerId, 0);
    }
    
    public List<BorrowRecord> findOverdueRecords() {
        return borrowRecordRepository.findOverdueRecords(LocalDateTime.now());
    }
    
    public long countUnreturnedByReaderId(Long readerId) {
        return borrowRecordRepository.countUnreturnedByReaderId(readerId);
    }
}
