package com.polysneaker.polysneaker.repository;

import com.polysneaker.polysneaker.entity.Product;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProductRepository extends JpaRepository<Product, Integer> {

    // Trang admin: tất cả sản phẩm (kèm danh mục + size để tính tồn kho)
    @Query("select distinct p from Product p join fetch p.category left join fetch p.details order by p.id desc")
    List<Product> findAllForAdmin();

    // Trang chủ: sản phẩm đang bán, mới nhất trước
    @Query("select p from Product p join fetch p.category c " +
           "where p.active = true and c.active = true order by p.createdAt desc, p.id desc")
    List<Product> findForHome(Pageable pageable);

    // Trang chủ: slideshow theo đối tượng ("ADULT" hoặc "KIDS"), sản phẩm đang bán, mới nhất trước
    @Query("select p from Product p join fetch p.category c " +
           "where p.active = true and c.active = true and p.audience = :audience " +
           "order by p.createdAt desc, p.id desc")
    List<Product> findForHomeByAudience(@Param("audience") String audience, Pageable pageable);

    // Form sửa: 1 sản phẩm kèm danh mục + size
    @Query("select p from Product p join fetch p.category left join fetch p.details where p.id = :id")
    Optional<Product> findDetailById(@Param("id") Integer id);

      // Tìm kiếm cũ (giữ nguyên để code đang gọi không bị lỗi)
    // v18: tìm thêm theo mã sản phẩm (vd NK-0012)
    @Query("""
       SELECT p FROM Product p
       WHERE (:categoryId IS NULL OR p.category.id = :categoryId)
         AND (LOWER(p.name) LIKE LOWER(CONCAT('%', :keyword, '%'))
              OR LOWER(p.productCode) LIKE LOWER(CONCAT('%', :keyword, '%')))
       """)
    List<Product> search(@Param("categoryId") Integer categoryId,
                         @Param("keyword") String keyword);

    // Trang /shop (khách): chỉ sản phẩm đang bán, lọc thêm theo đối tượng.
    // audience = null -> tất cả | "ADULT" -> người lớn | "KIDS" -> trẻ em.
    // keyword truyền chuỗi rỗng "" khi không tìm theo từ khóa.
    // v18: từ khóa khớp tên HOẶC mã sản phẩm (khách gõ NK-0012 vẫn ra)
    @Query("""
       SELECT p FROM Product p JOIN FETCH p.category c
       WHERE p.active = true AND c.active = true
         AND (:categoryId IS NULL OR c.id = :categoryId)
         AND (:audience IS NULL OR p.audience = :audience)
         AND (LOWER(p.name) LIKE LOWER(CONCAT('%', :keyword, '%'))
              OR LOWER(p.productCode) LIKE LOWER(CONCAT('%', :keyword, '%')))
       ORDER BY p.createdAt DESC, p.id DESC
       """)
    List<Product> searchForShop(@Param("categoryId") Integer categoryId,
                                @Param("audience") String audience,
                                @Param("keyword") String keyword);
}