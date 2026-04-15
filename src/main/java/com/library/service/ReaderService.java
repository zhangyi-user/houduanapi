package com.library.service;

import com.library.entity.Reader;
import com.library.repository.ReaderRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class ReaderService {
    
    @Autowired
    private ReaderRepository readerRepository;
    
    @Transactional
    public Reader save(Reader reader) {
        if (readerRepository.existsByReaderNumber(reader.getReaderNumber())) {
            throw new RuntimeException("读者编号已存在");
        }
        return readerRepository.save(reader);
    }
    
    @Transactional
    public Reader update(Long id, Reader reader) {
        Reader existing = readerRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("读者不存在"));
        
        if (!existing.getReaderNumber().equals(reader.getReaderNumber())
                && readerRepository.existsByReaderNumber(reader.getReaderNumber())) {
            throw new RuntimeException("读者编号已存在");
        }
        
        existing.setName(reader.getName());
        existing.setReaderNumber(reader.getReaderNumber());
        existing.setPhone(reader.getPhone());
        existing.setEmail(reader.getEmail());
        existing.setAddress(reader.getAddress());
        existing.setMaxBorrowCount(reader.getMaxBorrowCount());
        existing.setStatus(reader.getStatus());
        
        return readerRepository.save(existing);
    }
    
    public void delete(Long id) {
        readerRepository.deleteById(id);
    }
    
    public Optional<Reader> findById(Long id) {
        return readerRepository.findById(id);
    }
    
    public Optional<Reader> findByReaderNumber(String readerNumber) {
        return readerRepository.findByReaderNumber(readerNumber);
    }
    
    public Page<Reader> findAll(Pageable pageable) {
        return readerRepository.findAll(pageable);
    }
    
    public List<Reader> search(String keyword) {
        return readerRepository.findByNameContaining(keyword);
    }
    
    public List<Reader> findByStatus(Integer status) {
        return readerRepository.findByStatus(status);
    }
}
