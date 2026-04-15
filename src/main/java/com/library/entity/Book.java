package com.library.entity;

import lombok.Data;
import javax.persistence.*;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;
import java.math.BigDecimal;

@Data
@Entity
@Table(name = "books")
public class Book {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "图书名称不能为空")
    @Column(nullable = false)
    private String name;

    @NotBlank(message = "作者不能为空")
    @Column(nullable = false)
    private String author;

    @NotBlank(message = "ISBN不能为空")
    @Column(unique = true, nullable = false)
    private String isbn;

    @NotBlank(message = "出版社不能为空")
    @Column(nullable = false)
    private String publisher;

    @Column(name = "publish_date")
    private String publishDate;

    @NotNull(message = "价格不能为空")
    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal price;

    @Column(name = "total_count", nullable = false)
    private Integer totalCount = 1;

    @Column(name = "available_count", nullable = false)
    private Integer availableCount = 1;

    @Column(length = 1000)
    private String description;

    @Column(length = 50)
    private String category;
}
