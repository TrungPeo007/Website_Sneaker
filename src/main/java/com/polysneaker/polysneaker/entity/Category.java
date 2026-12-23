package com.polysneaker.polysneaker.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.DynamicUpdate;

@Entity
@Table(name = "Categories")
@DynamicUpdate
@Getter
@Setter
public class Category {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "CategoryId")
    private Integer id;

    @Column(name = "CategoryName", nullable = false, length = 100)
    private String name;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ParentId")
    private Category parent;

    @Column(name = "Description", length = 500)
    private String description;

    @Column(name = "IsActive", nullable = false)
    private boolean active = true;

    // v18: tiền tố mã SKU của hãng (Nike -> NK).
    // Khi thêm hãng mới: DB tự sinh bằng trigger (insertable = false nên Java không ghi lúc INSERT).
    // Admin sửa tay được (updatable mặc định true). @DynamicUpdate ở trên giúp mỗi lần sửa danh mục
    // chỉ ghi những cột thật sự đổi, không ghi đè nhầm tiền tố.
    @Column(name = "SkuPrefix", insertable = false, length = 6)
    private String skuPrefix;
}