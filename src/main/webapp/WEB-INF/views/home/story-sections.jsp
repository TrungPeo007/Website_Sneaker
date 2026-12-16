<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%--
    HAI MỤC TRANG CHỦ: "Cách Bảo Quản Giày" + "Không Gian Sáng Tạo"
    File: /WEB-INF/views/home/story-sections.jsp
    Gọi trong index.jsp (ngay dưới slider giày trẻ em, trước mục ngày giờ):
        <jsp:include page="/WEB-INF/views/home/story-sections.jsp"/>
    CSS: static/assets/css/customer/home-sections.css | JS: static/assets/js/home-sections.js

    ẢNH (không bắt buộc, chưa có thì khung hiện nền màu): đặt vào static/assets/images/
        care-guide.jpg       ảnh cho mục Cách Bảo Quản Giày
        creative-space.jpg   ảnh cho mục Không Gian Sáng Tạo
    Ảnh nên cao hơn rộng một chút (tỉ lệ 4:5), vì khung ảnh đứng yên và trượt theo khi kéo trang.

    MUỐN SỬA CHỮ: sửa trực tiếp trong các thẻ <h3 class="hs-title"> và <p class="hs-desc"> bên dưới.
    MUỐN THÊM / BỚT BƯỚC: copy hoặc xóa nguyên một khối <li class="hs-step">, nhớ đổi số 01, 02...
--%>

<link rel="stylesheet" href="${ctx}/static/assets/css/customer/home-sections.css">

<%-- ===================== 1. CÁCH BẢO QUẢN GIÀY (ảnh bên phải) ===================== --%>
<section class="sec hs-sec" id="care" aria-labelledby="careTitle">
    <div class="hs-wrap">

        <div class="hs-body">
            <div class="eyebrow">Giữ giày luôn như mới</div>
            <h2 class="sec-title" id="careTitle">Cách Bảo Quản Giày</h2>
            <p class="hs-intro">
                Một đôi giày đẹp cần được chăm sóc đúng cách. Chỉ vài thói quen nhỏ mỗi tuần sẽ giúp giày
                bền màu, giữ form và đồng hành cùng bạn lâu hơn.
            </p>

            <ol class="hs-steps">
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">01</span>
                    <div>
                        <h3 class="hs-title">Vệ Sinh Sau Mỗi Lần Mang</h3>
                        <p class="hs-desc">Dùng bàn chải mềm phủi bụi, lau nhẹ bằng khăn ẩm để bụi bẩn không kịp bám sâu vào chất liệu.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">02</span>
                    <div>
                        <h3 class="hs-title">Giặt Tay Đúng Cách</h3>
                        <p class="hs-desc">Dùng xà phòng dịu nhẹ pha loãng và chà nhẹ bằng bàn chải mềm. Không bỏ vào máy giặt hay máy sấy vì dễ làm bong keo và biến dạng giày.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">03</span>
                    <div>
                        <h3 class="hs-title">Phơi Nơi Thoáng Mát</h3>
                        <p class="hs-desc">Nhét giấy vào trong để giữ form và hút ẩm, phơi ở nơi có gió. Tránh nắng gắt vì dễ làm phai màu và giòn đế.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">04</span>
                    <div>
                        <h3 class="hs-title">Cất Giữ Cẩn Thận</h3>
                        <p class="hs-desc">Để giày trong hộp hoặc túi vải ở nơi khô ráo, thêm gói hút ẩm và không chồng vật nặng lên giày.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">05</span>
                    <div>
                        <h3 class="hs-title">Cho Giày Nghỉ Ngơi</h3>
                        <p class="hs-desc">Đừng mang một đôi liền nhiều ngày. Xoay vòng hai đến ba đôi để giày kịp khô và giữ độ đàn hồi của đế.</p>
                    </div>
                </li>
            </ol>
        </div>

        <div class="hs-media">
            <div class="hs-frame">
                <svg class="hs-ph" aria-hidden="true"><use href="#ic-shoe"/></svg>
                <img class="hs-img" src="${ctx}/static/assets/images/meo-bao-quan-giay-dep.jpg" alt="Chăm sóc và bảo quản giày sneaker"
                     loading="lazy" onerror="this.style.display='none'">
            </div>
        </div>

    </div>
</section>

<%-- ===================== 2. KHÔNG GIAN SÁNG TẠO (ảnh bên trái) ===================== --%>
<section class="sec hs-sec hs-rev" id="creative" aria-labelledby="creativeTitle">
    <div class="hs-wrap">

        <div class="hs-body">
            <div class="eyebrow">Câu chuyện PolySneaker</div>
            <h2 class="sec-title" id="creativeTitle">Không Gian Sáng Tạo</h2>
            <p class="hs-intro">
                PolySneaker không chỉ bán giày. Chúng tôi là nơi những người yêu sneaker tìm cảm hứng phối đồ
                và chọn cho mình đôi giày đúng phong cách. Mỗi đôi giày đều được tuyển chọn, kiểm định kỹ
                và gói ghém cẩn thận trước khi đến tay bạn.
            </p>

            <ol class="hs-steps">
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">01</span>
                    <div>
                        <h3 class="hs-title">Tuyển Chọn Mẫu Giày</h3>
                        <p class="hs-desc">Chúng tôi chọn những mẫu giày chính hãng, form chuẩn, hợp phong cách Nhật – Hàn và nhịp sống năng động mỗi ngày.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">02</span>
                    <div>
                        <h3 class="hs-title">Kiểm Định Hai Lớp</h3>
                        <p class="hs-desc">Từng đôi giày được kiểm tra tỉ mỉ hai lớp, từ đường chỉ, keo dán đến form giày, để bạn nhận đúng sản phẩm 100% chính hãng.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">03</span>
                    <div>
                        <h3 class="hs-title">Phối Đồ Cùng LookBook</h3>
                        <p class="hs-desc">Những bộ ảnh phối đồ trong LookBook giúp bạn dễ hình dung đôi giày sẽ hợp với phong cách của mình như thế nào.</p>
                    </div>
                </li>
                <li class="hs-step">
                    <span class="hs-num" aria-hidden="true">04</span>
                    <div>
                        <h3 class="hs-title">Đóng Gói &amp; Giao Nhanh</h3>
                        <p class="hs-desc">Giày được đóng hộp carton hai lớp chống va đập, giao nhanh trong 2 giờ ở khu vực nội thành và hỗ trợ đổi size tận nhà trong 30 ngày.</p>
                    </div>
                </li>
            </ol>
        </div>

        <div class="hs-media">
            <div class="hs-frame">
                <svg class="hs-ph" aria-hidden="true"><use href="#ic-shoe"/></svg>
                <img class="hs-img" src="${ctx}/static/assets/images/sneaker-sangtao.jpg" alt="Không gian sáng tạo của PolySneaker"
                     loading="lazy" onerror="this.style.display='none'">
            </div>
        </div>

    </div>
</section>

<script src="${ctx}/static/assets/js/home-sections.js"></script>
