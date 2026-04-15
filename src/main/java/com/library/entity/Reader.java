package com.library.entity;

import lombok.Data;
import javax.persistence.*;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Pattern;

@Data
@Entity
@Table(name = "readers")
public class Reader {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "读者姓名不能为空")
    @Column(nullable = false)
    private String name;

    @NotBlank(message = "读者编号不能为空")
    @Column(unique = true, nullable = false)
    private String readerNumber;

    @NotBlank(message = "电话号码不能为空")
    @Pattern(regexp = "^1[3-9]\\d{9}$", message = "手机号格式不正确")
    @Column(nullable = false)
    private String phone;

    @Column(nullable = false)
    private String email;

    @Column(length = 200)
    private String address;

    @Column(name = "max_borrow_count", nullable = false)
    private Integer maxBorrowCount = 5;

    @Column(name = "status", nullable = false)
    private Integer status = 1;
}
