<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>

<c:set var="pageTitle" value="${empty form.id ? 'Thêm bộ sưu tập' : 'Sửa bộ sưu tập'}" />
<c:set var="adminMenu" value="lookbooks" />
<c:set var="pageCss" value="lookbooks/admin-lookbooks.css" />
<%@ include file="/WEB-INF/views/layouts/admin-header.jsp" %>

<style>
    /* Chọn sản phẩm cho bộ sưu tập (góc vuông, không bo tròn) */
    .lbs-box { border: 1.5px solid #F2D9A8; background: #fff; }
    .lbs-bar {
        display: flex; flex-wrap: wrap; align-items: center; gap: 10px;
        padding: 10px 12px; border-bottom: 1px solid #F3E6CB; background: #FFFDF8;
    }
    .lbs-bar input[type="search"] {
        flex: 1; min-width: 180px; padding: 9px 12px;
        border: 1.5px solid #F2D9A8; border-radius: 0; background: #fff; font: inherit;
    }
    .lbs-bar input[type="search"]:focus { outline: none; border-color: #F7941D; }
    .lbs-count { margin-left: auto; font-size: 12.5px; font-weight: 800; color: #D97706; white-space: nowrap; }

    .lbs-list { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); max-height: 340px; overflow-y: auto; }
    .lbs-item {
        position: relative; display: flex; align-items: center; gap: 12px;
        padding: 12px 14px; border-bottom: 1px solid #F8EEDA; cursor: pointer;
        font-size: 14px; line-height: 1.4; color: #5C4430;
        transition: background .2s;
    }
    .lbs-item:hover { background: #FFF6E6; }
    .lbs-item[hidden] { display: none; }
    .lbs-item input { position: absolute; opacity: 0; pointer-events: none; }

    .lbs-item i {
        position: relative; flex: none; width: 20px; height: 20px;
        border: 2px solid #D9C3A0; background: #fff;
        transition: background .2s, border-color .2s;
    }
    .lbs-item i::after {
        content: ""; position: absolute; left: 5px; top: 1px; width: 5px; height: 10px;
        border: solid #fff; border-width: 0 2px 2px 0;
        transform: rotate(45deg) scale(0); transition: transform .2s;
    }
    .lbs-item input:checked + i { background: #F7941D; border-color: #F7941D; }
    .lbs-item input:checked + i::after { transform: rotate(45deg) scale(1); }
    .lbs-item input:checked ~ span { font-weight: 800; color: #6E3A12; }
    .lbs-item input:focus-visible + i { outline: 2px solid #F7941D; outline-offset: 2px; }

    .lbs-none { padding: 22px 16px; text-align: center; font-size: 13.5px; color: #9A8C7E; }

    /* Nhóm tiêu đề lớn trong form */
    .sec-h {
        margin: 34px 0 6px; padding-top: 22px; border-top: 2px solid #F3E6CB;
        font-size: 13px; font-weight: 800; letter-spacing: 1.6px; text-transform: uppercase; color: #D97706;
    }
    .sec-h:first-of-type { margin-top: 8px; border-top: 0; padding-top: 0; }

    /* Điểm nổi bật */
    .hl-row { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.7fr) auto; gap: 10px; margin-bottom: 10px; align-items: start; }
    .hl-row input[type="text"] {
        width: 100%; padding: 10px 12px; border: 1.5px solid #F2D9A8; border-radius: 0; background: #fff; font: inherit;
    }
    .hl-row input[type="text"]:focus { outline: none; border-color: #F7941D; }
    .hl-tools { display: flex; gap: 4px; }
    .hl-btn {
        width: 38px; height: 40px; border: 1.5px solid #F2D9A8; border-radius: 0; background: #fff;
        font: inherit; font-size: 16px; line-height: 1; cursor: pointer; color: #5C4430;
    }
    .hl-btn:hover:not(:disabled) { background: #FFF6E6; border-color: #F7941D; }
    .hl-btn.del:hover:not(:disabled) { background: #E5484D; border-color: #E5484D; color: #fff; }
    .hl-btn:disabled { opacity: .35; cursor: default; }

    .alt-input { margin-top: 6px; }

    @media (max-width: 700px) {
        .lbs-list { grid-template-columns: minmax(0, 1fr); }
        .hl-row { grid-template-columns: minmax(0, 1fr); }
        .hl-tools { justify-content: flex-end; }
    }
</style>

        <h1 class="page-title">${empty form.id ? 'Thêm bộ sưu tập mới' : 'Chỉnh sửa bộ sưu tập'}</h1>
        <p class="page-sub">Nhập nội dung, ảnh và sản phẩm cho bộ sưu tập. Phần nào để trống thì trang khách tự ẩn phần đó, không hiện khung rỗng. Chỉ ghi thông tin có thật.</p>

        <c:if test="${not empty error}">
            <div class="alert"><c:out value="${error}"/></div>
        </c:if>

        <form action="${ctx}/admin/lookbooks/save" method="post" class="card lb-form" id="lbForm">
            <c:if test="${not empty form.id}">
                <input type="hidden" name="id" value="${form.id}">
            </c:if>

            <%-- ================= THÔNG TIN CƠ BẢN ================= --%>
            <div class="sec-h">Thông tin cơ bản</div>

            <div class="field">
                <label class="f" for="title">Tên bộ sưu tập <span class="req">*</span></label>
                <input type="text" id="title" name="title" maxlength="150" required autofocus
                       placeholder="VD: Amber Street"
                       value="<c:out value='${form.title}'/>">
            </div>

            <div class="field-row">
                <div class="field">
                    <label class="f" for="slug">Slug (đường dẫn) <span class="opt">(tuỳ chọn)</span></label>
                    <input type="text" id="slug" name="slug" maxlength="160" placeholder="VD: amber-street"
                           value="<c:out value='${form.slug}'/>">
                    <div class="hint">Chữ thường không dấu, số, gạch ngang, bắt đầu bằng chữ cái. Để trống sẽ tự tạo từ tên.</div>
                </div>
                <div class="field">
                    <label class="f" for="releaseLabel">Mùa / thời gian phát hành <span class="opt">(tuỳ chọn)</span></label>
                    <input type="text" id="releaseLabel" name="releaseLabel" maxlength="60" placeholder="VD: Thu Đông 2026"
                           value="<c:out value='${form.releaseLabel}'/>">
                </div>
            </div>

            <div class="field">
                <label class="f" for="shortDescription">Mô tả ngắn <span class="opt">(hiện ở danh sách và banner)</span></label>
                <input type="text" id="shortDescription" name="shortDescription" maxlength="300"
                       placeholder="Một câu ngắn gọn về phong cách của bộ sưu tập"
                       value="<c:out value='${form.shortDescription}'/>">
            </div>

            <div class="field">
                <label class="f" for="description">Mô tả chi tiết <span class="opt">(tuỳ chọn, dùng khi chưa có mô tả ngắn)</span></label>
                <textarea id="description" name="description" maxlength="1000"
                          placeholder="Một hai câu giới thiệu phong cách của bộ sưu tập"><c:out value="${form.description}"/></textarea>
            </div>

            <div class="field-row">
                <div class="field">
                    <label class="f" for="sortOrder">Thứ tự</label>
                    <input type="number" id="sortOrder" name="sortOrder" min="0" max="9999" step="1"
                           value="${empty form.sortOrder ? 0 : form.sortOrder}">
                    <div class="hint">Số nhỏ đứng trước.</div>
                </div>
                <div class="field">
                    <label class="f">Nhãn ở trang danh sách</label>
                    <%-- Ô ẩn "_featured": báo cho Spring biết checkbox có mặt trong form, bỏ tick thì mới lưu là false --%>
                    <input type="hidden" name="_featured" value="on">
                    <label class="check">
                        <input type="checkbox" name="featured" value="true" ${form.featured ? 'checked' : ''}>
                        Đánh dấu "Nổi bật"
                    </label>
                </div>
            </div>

            <%-- ================= NỘI DUNG ================= --%>
            <div class="sec-h">Nội dung</div>

            <div class="field">
                <label class="f" for="introduction">Giới thiệu bộ sưu tập <span class="opt">(tuỳ chọn)</span></label>
                <textarea id="introduction" name="introduction" maxlength="5000" rows="5"
                          placeholder="Tổng quan, chủ đề chính, cảm hứng và thông điệp. Tránh lặp lại nguyên văn mô tả ở banner."><c:out value="${form.introduction}"/></textarea>
                <div class="hint">Xuống dòng sẽ được giữ nguyên khi hiện cho khách.</div>
            </div>

            <div class="field">
                <label class="f" for="story">Câu chuyện bộ sưu tập <span class="opt">(tuỳ chọn)</span></label>
                <textarea id="story" name="story" maxlength="5000" rows="5"
                          placeholder="Ý nghĩa tên gọi, cảm hứng thiết kế, chi tiết đặc trưng, điểm khác biệt."><c:out value="${form.story}"/></textarea>
            </div>

            <div class="field">
                <div class="lbp-head">
                    <label class="f">Điểm nổi bật <span class="opt">(tuỳ chọn, tối đa 12)</span></label>
                    <button type="button" class="btn-sm" id="hlAdd">+ Thêm điểm nổi bật</button>
                </div>
                <div id="hlList">
                    <c:forEach var="h" items="${form.highlights}" varStatus="st">
                        <div class="hl-row">
                            <input type="text" data-h="title" name="highlights[${st.index}].title" maxlength="100"
                                   placeholder="Tiêu đề ngắn" value="<c:out value='${h.title}'/>">
                            <input type="text" data-h="description" name="highlights[${st.index}].description" maxlength="300"
                                   placeholder="Mô tả ngắn (tuỳ chọn)" value="<c:out value='${h.description}'/>">
                            <div class="hl-tools">
                                <button type="button" class="hl-btn" data-act="up" aria-label="Dời lên">↑</button>
                                <button type="button" class="hl-btn" data-act="down" aria-label="Dời xuống">↓</button>
                                <button type="button" class="hl-btn del" data-act="del" aria-label="Xóa">×</button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
                <div class="lbp-empty" id="hlEmpty">Chưa có điểm nổi bật nào. Chỉ ghi điều đã được xác nhận (phối màu, chất liệu, chi tiết thiết kế...).</div>
            </div>

            <%-- ================= SẢN PHẨM ================= --%>
            <div class="sec-h">Sản phẩm</div>

            <div class="field">
                <label class="f">Sản phẩm thuộc bộ sưu tập <span class="opt">(chọn nhiều)</span></label>

                <%-- Gom id đã chọn thành chuỗi ",1,5,9," để đối chiếu (không phụ thuộc kiểu Integer/Long) --%>
                <c:set var="pidCsv" value="," />
                <c:forEach var="x" items="${form.productIds}">
                    <c:set var="pidCsv" value="${pidCsv}${x}," />
                </c:forEach>

                <c:choose>
                    <c:when test="${not empty productOptions}">
                        <div class="lbs-box" id="prodBox">
                            <div class="lbs-bar">
                                <input type="search" id="prodSearch" placeholder="Tìm sản phẩm theo tên..." autocomplete="off">
                                <button type="button" class="btn-sm" id="prodAll">Chọn các mục đang hiện</button>
                                <button type="button" class="btn-sm" id="prodNone">Bỏ chọn hết</button>
                                <span class="lbs-count" id="prodCount"></span>
                            </div>
                            <div class="lbs-list" id="prodList">
                                <c:forEach var="o" items="${productOptions}">
                                    <c:set var="needle" value=",${o.id}," />
                                    <label class="lbs-item" data-name="<c:out value='${o.name}'/>">
                                        <input type="checkbox" name="productIds" value="${o.id}" ${fn:contains(pidCsv, needle) ? 'checked' : ''}>
                                        <i></i>
                                        <span><c:out value="${o.name}"/></span>
                                    </label>
                                </c:forEach>
                            </div>
                            <div class="lbs-none" id="prodNoneMsg" hidden>Không tìm thấy sản phẩm nào khớp.</div>
                        </div>
                        <div class="hint">Sản phẩm đã gắn vào ảnh bên dưới cũng tự hiện trong bộ sưu tập, không cần chọn lại ở đây. Sản phẩm đang ẩn không hiện cho khách.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="lbp-empty">Chưa có sản phẩm nào. Hãy thêm sản phẩm trong trang quản lý sản phẩm trước.</div>
                    </c:otherwise>
                </c:choose>
            </div>

            <%-- ================= HÌNH ẢNH + VIDEO ================= --%>
            <div class="sec-h">Hình ảnh và video</div>

            <c:forEach var="k" items="cover,banner,og">
                <c:set var="prop" value="${k}ImageUrl" />
                <div class="field">
                    <label class="f">
                        <c:choose>
                            <c:when test="${k == 'cover'}">Ảnh đại diện <span class="opt">(thumbnail; để trống sẽ lấy ảnh đầu tiên trong bộ sưu tập)</span></c:when>
                            <c:when test="${k == 'banner'}">Ảnh banner <span class="opt">(ảnh rộng đầu trang chi tiết; để trống sẽ dùng ảnh đại diện)</span></c:when>
                            <c:otherwise>Ảnh chia sẻ - OG Image <span class="opt">(hiện khi chia sẻ link lên Facebook, Zalo; để trống sẽ dùng ảnh banner)</span></c:otherwise>
                        </c:choose>
                    </label>
                    <input type="hidden" id="${k}ImageUrl" name="${k}ImageUrl" value="<c:out value='${form[prop]}'/>">
                    <input type="file" id="${k}File" accept="image/*,.heic,.heif,.avif,.jfif,.jxl,.tif,.tiff" hidden>

                    <div class="upload-row">
                        <button type="button" class="btn-sm" id="${k}Browse">Chọn ảnh</button>
                        <button type="button" class="btn-sm" id="${k}Clear" hidden>Xóa ảnh</button>
                        <span class="file-name" id="${k}Name">Chưa chọn ảnh</span>
                    </div>
                    <div class="hint" id="${k}Hint">Chọn file ảnh bất kỳ, tối đa 5MB.</div>
                    <div class="cover-preview">
                        <span id="${k}Txt">Chưa có ảnh</span>
                        <img id="${k}Img" alt="Xem trước ảnh">
                    </div>
                </div>
            </c:forEach>

            <div class="field">
                <label class="f" for="videoUrl">Video giới thiệu <span class="opt">(tuỳ chọn)</span></label>
                <input type="text" id="videoUrl" name="videoUrl" maxlength="500"
                       placeholder="Link YouTube, Vimeo hoặc file .mp4"
                       value="<c:out value='${form.videoUrl}'/>">
                <div class="hint">Dán link đầy đủ, bắt đầu bằng https://. Khách bấm vào mới tải video.</div>
            </div>

            <%-- ===== Các ảnh trong bộ sưu tập ===== --%>
            <div class="field">
                <div class="lbp-head">
                    <label class="f">Thư viện ảnh <span class="opt">(tối đa 24 ảnh)</span></label>
                    <button type="button" class="btn-sm" id="photoAdd">+ Thêm ảnh</button>
                </div>
                <input type="file" id="photoFile" accept="image/*,.heic,.heif,.avif,.jfif,.jxl,.tif,.tiff" multiple hidden>

                <div class="lbp-list" id="photoList">
                    <c:forEach var="it" items="${form.items}" varStatus="st">
                        <div class="lbp-row">
                            <div class="lbp-thumb"><img alt=""><span class="lbp-num"></span></div>
                            <div class="lbp-fields">
                                <input type="hidden" data-f="imageUrl" name="items[${st.index}].imageUrl"
                                       value="<c:out value='${it.imageUrl}'/>">
                                <input type="text" data-f="caption" name="items[${st.index}].caption" maxlength="300"
                                       placeholder="Chú thích ảnh (tuỳ chọn)" value="<c:out value='${it.caption}'/>">
                                <input type="text" data-f="altText" name="items[${st.index}].altText" maxlength="200" class="alt-input"
                                       placeholder="Mô tả ảnh cho SEO / người khiếm thị (tuỳ chọn)" value="<c:out value='${it.altText}'/>">
                                <select data-f="productId" name="items[${st.index}].productId">
                                    <option value="">Không gắn sản phẩm</option>
                                    <c:forEach var="o" items="${productOptions}">
                                        <option value="${o.id}" ${o.id == it.productId ? 'selected' : ''}><c:out value="${o.name}"/></option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="lbp-tools">
                                <button type="button" class="lbp-btn" data-act="up" aria-label="Dời lên">↑</button>
                                <button type="button" class="lbp-btn" data-act="down" aria-label="Dời xuống">↓</button>
                                <button type="button" class="lbp-btn del" data-act="del" aria-label="Xóa ảnh">×</button>
                            </div>
                        </div>
                    </c:forEach>
                </div>

                <div class="lbp-empty" id="photoEmpty">Chưa có ảnh nào. Bấm "+ Thêm ảnh" để chọn ảnh từ máy (chọn được nhiều ảnh cùng lúc).</div>
                <div class="hint" id="photoHint">Thứ tự các ảnh ở đây là thứ tự khách nhìn thấy. Gắn sản phẩm vào ảnh thì khách bấm được sang trang sản phẩm.</div>
            </div>

            <%-- ================= XUẤT BẢN ================= --%>
            <div class="sec-h">Xuất bản</div>

            <div class="field-row">
                <div class="field">
                    <label class="f" for="status">Trạng thái</label>
                    <select id="status" name="status">
                        <option value="DRAFT" ${form.status == 'DRAFT' ? 'selected' : ''}>Bản nháp (khách không thấy)</option>
                        <option value="PUBLISHED" ${form.status == 'PUBLISHED' ? 'selected' : ''}>Xuất bản (khách thấy)</option>
                        <option value="ARCHIVED" ${form.status == 'ARCHIVED' ? 'selected' : ''}>Lưu trữ (ẩn, giữ lại)</option>
                    </select>
                </div>
            </div>

            <div class="field-row">
                <div class="field">
                    <label class="f" for="publishAt">Bắt đầu hiển thị <span class="opt">(tuỳ chọn)</span></label>
                    <input type="datetime-local" id="publishAt" name="publishAt" value="<c:out value='${form.publishAt}'/>">
                    <div class="hint">Trống = hiện ngay khi xuất bản.</div>
                </div>
                <div class="field">
                    <label class="f" for="unpublishAt">Kết thúc hiển thị <span class="opt">(tuỳ chọn)</span></label>
                    <input type="datetime-local" id="unpublishAt" name="unpublishAt" value="<c:out value='${form.unpublishAt}'/>">
                    <div class="hint">Trống = không tự ẩn.</div>
                </div>
            </div>

            <%-- ================= SEO ================= --%>
            <div class="sec-h">SEO</div>

            <div class="field">
                <label class="f" for="seoTitle">SEO Title <span class="opt">(tuỳ chọn, nên dưới 60 ký tự)</span></label>
                <input type="text" id="seoTitle" name="seoTitle" maxlength="160"
                       placeholder="Để trống sẽ dùng tên bộ sưu tập" value="<c:out value='${form.seoTitle}'/>">
            </div>

            <div class="field">
                <label class="f" for="seoDescription">SEO Description <span class="opt">(tuỳ chọn, nên dưới 160 ký tự)</span></label>
                <textarea id="seoDescription" name="seoDescription" maxlength="320" rows="3"
                          placeholder="Để trống sẽ dùng mô tả ngắn"><c:out value="${form.seoDescription}"/></textarea>
            </div>

            <div class="form-actions">
                <a href="${ctx}/admin/lookbooks" class="btn-cancel">Hủy</a>
                <button type="submit" class="btn-save">${empty form.id ? 'Thêm bộ sưu tập' : 'Lưu thay đổi'}</button>
            </div>
        </form>

<%-- Mẫu một dòng ảnh mới (JS nhân bản mỗi khi tải ảnh lên) --%>
<template id="photoTpl">
    <div class="lbp-row">
        <div class="lbp-thumb"><img alt=""><span class="lbp-num"></span></div>
        <div class="lbp-fields">
            <input type="hidden" data-f="imageUrl">
            <input type="text" data-f="caption" maxlength="300" placeholder="Chú thích ảnh (tuỳ chọn)">
            <input type="text" data-f="altText" maxlength="200" class="alt-input" placeholder="Mô tả ảnh cho SEO / người khiếm thị (tuỳ chọn)">
            <select data-f="productId">
                <option value="">Không gắn sản phẩm</option>
                <c:forEach var="o" items="${productOptions}">
                    <option value="${o.id}"><c:out value="${o.name}"/></option>
                </c:forEach>
            </select>
        </div>
        <div class="lbp-tools">
            <button type="button" class="lbp-btn" data-act="up" aria-label="Dời lên">↑</button>
            <button type="button" class="lbp-btn" data-act="down" aria-label="Dời xuống">↓</button>
            <button type="button" class="lbp-btn del" data-act="del" aria-label="Xóa ảnh">×</button>
        </div>
    </div>
</template>

<%-- Mẫu một dòng điểm nổi bật --%>
<template id="hlTpl">
    <div class="hl-row">
        <input type="text" data-h="title" maxlength="100" placeholder="Tiêu đề ngắn">
        <input type="text" data-h="description" maxlength="300" placeholder="Mô tả ngắn (tuỳ chọn)">
        <div class="hl-tools">
            <button type="button" class="hl-btn" data-act="up" aria-label="Dời lên">↑</button>
            <button type="button" class="hl-btn" data-act="down" aria-label="Dời xuống">↓</button>
            <button type="button" class="hl-btn del" data-act="del" aria-label="Xóa">×</button>
        </div>
    </div>
</template>

<script>
    // Nhận mọi file ảnh: trình duyệt báo là ảnh (image/...) hoặc đuôi file là đuôi ảnh quen thuộc
    var IMG_EXT = /\.(jpe?g|jfif|pjpeg|pjp|png|apng|gif|webp|avif|bmp|dib|tiff?|svg|ico|cur|heic|heif|jxl|jp2|j2k|jpx|psd|tga|dds|hdr|exr|pcx|pnm|pbm|pgm|ppm|wbmp|xbm)$/i;
    function isImageFile(file) {
        return (file.type && file.type.indexOf('image/') === 0) || IMG_EXT.test(file.name || '');
    }

    /* ---------- Chọn sản phẩm cho bộ sưu tập ---------- */
    (function () {
        var box = document.getElementById('prodBox');
        if (!box) return;

        var items = Array.prototype.slice.call(box.querySelectorAll('.lbs-item'));
        var search = document.getElementById('prodSearch');
        var count = document.getElementById('prodCount');
        var noneMsg = document.getElementById('prodNoneMsg');

        // bỏ dấu tiếng Việt để tìm "giay" ra "Giày"
        function norm(s) {
            return (s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd');
        }

        function updateCount() {
            var n = items.filter(function (it) { return it.querySelector('input').checked; }).length;
            count.textContent = 'Đã chọn ' + n + ' / ' + items.length + ' sản phẩm';
        }

        function applyFilter() {
            var q = norm(search.value.trim());
            var shown = 0;
            items.forEach(function (it) {
                var ok = !q || norm(it.getAttribute('data-name')).indexOf(q) !== -1;
                it.hidden = !ok;
                if (ok) shown++;
            });
            noneMsg.hidden = shown > 0;
        }

        search.addEventListener('input', applyFilter);
        // Enter trong ô tìm kiếm không được gửi form
        search.addEventListener('keydown', function (e) { if (e.key === 'Enter') e.preventDefault(); });

        document.getElementById('prodAll').addEventListener('click', function () {
            items.forEach(function (it) { if (!it.hidden) it.querySelector('input').checked = true; });
            updateCount();
        });
        document.getElementById('prodNone').addEventListener('click', function () {
            items.forEach(function (it) { it.querySelector('input').checked = false; });
            updateCount();
        });
        box.addEventListener('change', updateCount);

        updateCount();
    })();

    /* ---------- Điểm nổi bật ---------- */
    (function () {
        var MAX_HL = 12;
        var list = document.getElementById('hlList');
        var empty = document.getElementById('hlEmpty');
        var addBtn = document.getElementById('hlAdd');
        var tpl = document.getElementById('hlTpl');

        function rows() { return Array.prototype.slice.call(list.querySelectorAll('.hl-row')); }

        function refresh() {
            var rs = rows();
            rs.forEach(function (row, i) {
                row.querySelectorAll('[data-h]').forEach(function (el) {
                    el.name = 'highlights[' + i + '].' + el.getAttribute('data-h');
                });
                row.querySelector('[data-act="up"]').disabled = (i === 0);
                row.querySelector('[data-act="down"]').disabled = (i === rs.length - 1);
            });
            empty.hidden = rs.length > 0;
            addBtn.style.display = rs.length >= MAX_HL ? 'none' : '';
        }

        addBtn.addEventListener('click', function () {
            if (rows().length >= MAX_HL) return;
            var node = tpl.content.firstElementChild.cloneNode(true);
            list.appendChild(node);
            refresh();
            node.querySelector('[data-h="title"]').focus();
        });

        list.addEventListener('click', function (e) {
            var btn = e.target.closest('.hl-btn');
            if (!btn) return;
            var row = btn.closest('.hl-row');
            var act = btn.getAttribute('data-act');
            if (act === 'del') {
                row.remove();
            } else if (act === 'up' && row.previousElementSibling) {
                list.insertBefore(row, row.previousElementSibling);
            } else if (act === 'down' && row.nextElementSibling) {
                list.insertBefore(row.nextElementSibling, row);
            }
            refresh();
        });

        // Enter trong ô điểm nổi bật không được gửi form
        list.addEventListener('keydown', function (e) { if (e.key === 'Enter') e.preventDefault(); });
        document.getElementById('lbForm').addEventListener('submit', refresh);

        refresh();
    })();

    /* ---------- Ảnh đại diện / banner / OG + thư viện ảnh ---------- */
    (function () {
        var ctx = '${ctx}';
        var MAX_SIZE = 5 * 1024 * 1024;
        var MAX_PHOTOS = 24;

        var form = document.getElementById('lbForm');
        var uploading = 0;

        function resolve(v) {
            v = (v || '').trim();
            if (!v) return '';
            if (/^https?:\/\//i.test(v)) return v;
            if (v.charAt(0) === '/') return ctx + v;
            return ctx + '/static/assets/images/' + v;
        }

        // Kiểm tra một file trước khi tải lên: trả về lời báo lỗi, hoặc null nếu ổn
        function check(file) {
            if (!isImageFile(file)) return 'không phải file ảnh';
            if (file.size > MAX_SIZE) return 'quá lớn (tối đa 5MB)';
            return null;
        }

        // Tải một ảnh lên server, trả về Promise với tên file do server đặt
        function upload(file) {
            var data = new FormData();
            data.append('file', file);
            return fetch(ctx + '/admin/upload/image', { method: 'POST', body: data, credentials: 'same-origin' })
                .then(function (res) {
                    return res.json().catch(function () { return {}; }).then(function (body) {
                        if (!res.ok || !body.fileName) {
                            throw new Error(body.error || 'Tải ảnh thất bại, hãy thử lại hoặc đăng nhập lại.');
                        }
                        return body.fileName;
                    });
                });
        }

        function setMsg(el, text, type) {
            el.textContent = text;
            el.className = 'hint' + (type ? ' ' + type : '');
        }

        /* ----- Ô chọn 1 ảnh (dùng cho: cover, banner, og) ----- */
        function singleImage(key) {
            var input = document.getElementById(key + 'ImageUrl');
            var file = document.getElementById(key + 'File');
            var browse = document.getElementById(key + 'Browse');
            var clear = document.getElementById(key + 'Clear');
            var nameEl = document.getElementById(key + 'Name');
            var hint = document.getElementById(key + 'Hint');
            var img = document.getElementById(key + 'Img');
            var txt = document.getElementById(key + 'Txt');
            if (!input || !file) return;

            var hintDefault = hint.textContent;
            var emptyText = txt.textContent;

            function show() {
                var v = input.value.trim();
                var src = resolve(v);
                nameEl.textContent = v || 'Chưa chọn ảnh';
                clear.hidden = !v;
                if (!src) {
                    img.style.display = 'none';
                    txt.style.display = '';
                    txt.textContent = emptyText;
                    return;
                }
                img.onload = function () { img.style.display = 'block'; txt.style.display = 'none'; };
                img.onerror = function () { img.style.display = 'none'; txt.style.display = ''; txt.textContent = 'Không xem trước được ảnh này'; };
                img.src = src;
            }

            browse.addEventListener('click', function () { file.click(); });
            clear.addEventListener('click', function () {
                input.value = '';
                file.value = '';
                setMsg(hint, hintDefault, '');
                show();
            });

            file.addEventListener('change', function () {
                var f = file.files[0];
                file.value = '';
                if (!f) return;
                var err = check(f);
                if (err) { setMsg(hint, '"' + f.name + '" ' + err + '.', 'err'); return; }

                uploading++;
                browse.disabled = true;
                setMsg(hint, 'Đang tải ảnh lên...', '');
                upload(f)
                    .then(function (name) { input.value = name; setMsg(hint, 'Đã tải ảnh lên.', 'ok'); show(); })
                    .catch(function (e) { setMsg(hint, e.message, 'err'); })
                    .then(function () { uploading--; browse.disabled = false; });
            });

            show();
        }

        singleImage('cover');
        singleImage('banner');
        singleImage('og');

        /* ----- Các ảnh trong thư viện ----- */
        var list = document.getElementById('photoList');
        var addBtn = document.getElementById('photoAdd');
        var photoFile = document.getElementById('photoFile');
        var empty = document.getElementById('photoEmpty');
        var photoHint = document.getElementById('photoHint');
        var tpl = document.getElementById('photoTpl');
        var photoDefault = photoHint.textContent;

        function rows() { return Array.prototype.slice.call(list.querySelectorAll('.lbp-row')); }

        // Đánh số lại thứ tự, đặt lại tên ô cho đúng chỉ số (items[0], items[1]...), khóa nút ở đầu/cuối
        function refresh() {
            var rs = rows();
            rs.forEach(function (row, i) {
                row.querySelectorAll('[data-f]').forEach(function (el) {
                    el.name = 'items[' + i + '].' + el.getAttribute('data-f');
                });
                row.querySelector('.lbp-num').textContent = i + 1;

                var img = row.querySelector('img');
                var src = resolve(row.querySelector('[data-f="imageUrl"]').value);
                if (img.getAttribute('src') !== src) img.setAttribute('src', src);
                img.onerror = function () { row.classList.add('broken'); };

                row.querySelector('[data-act="up"]').disabled = (i === 0);
                row.querySelector('[data-act="down"]').disabled = (i === rs.length - 1);
            });
            empty.hidden = rs.length > 0;
            addBtn.style.display = rs.length >= MAX_PHOTOS ? 'none' : '';
        }

        function addRow(fileName) {
            var node = tpl.content.firstElementChild.cloneNode(true);
            node.querySelector('[data-f="imageUrl"]').value = fileName;
            list.appendChild(node);
        }

        // Dời lên / dời xuống / xóa
        list.addEventListener('click', function (e) {
            var btn = e.target.closest('.lbp-btn');
            if (!btn) return;
            var row = btn.closest('.lbp-row');
            var act = btn.getAttribute('data-act');
            if (act === 'del') {
                row.remove();
            } else if (act === 'up' && row.previousElementSibling) {
                list.insertBefore(row, row.previousElementSibling);
            } else if (act === 'down' && row.nextElementSibling) {
                list.insertBefore(row.nextElementSibling, row);
            }
            setMsg(photoHint, photoDefault, '');
            refresh();
        });

        addBtn.addEventListener('click', function () { photoFile.click(); });

        photoFile.addEventListener('change', function () {
            var files = Array.prototype.slice.call(photoFile.files);
            photoFile.value = '';
            if (!files.length) return;

            var notes = [];
            var room = MAX_PHOTOS - rows().length;
            if (files.length > room) {
                notes.push('Chỉ thêm được ' + Math.max(room, 0) + ' ảnh nữa, các ảnh dư đã bị bỏ qua.');
                files = files.slice(0, Math.max(room, 0));
            }

            var valid = files.filter(function (f) {
                var err = check(f);
                if (err) { notes.push('"' + f.name + '" ' + err + '.'); return false; }
                return true;
            });
            if (!valid.length) { setMsg(photoHint, notes.join(' ') || photoDefault, 'err'); return; }

            uploading++;
            addBtn.disabled = true;
            var done = 0;
            setMsg(photoHint, 'Đang tải ảnh 1/' + valid.length + '...', '');

            // Tải lần lượt từng ảnh để giữ đúng thứ tự đã chọn
            valid.reduce(function (chain, file) {
                return chain.then(function () {
                    return upload(file)
                        .then(function (name) { addRow(name); refresh(); })
                        .catch(function (e) { notes.push('"' + file.name + '": ' + e.message); })
                        .then(function () {
                            done++;
                            if (done < valid.length) setMsg(photoHint, 'Đang tải ảnh ' + (done + 1) + '/' + valid.length + '...', '');
                        });
                });
            }, Promise.resolve()).then(function () {
                uploading--;
                addBtn.disabled = false;
                if (notes.length) setMsg(photoHint, notes.join(' '), 'err');
                else setMsg(photoHint, 'Đã tải ' + valid.length + ' ảnh lên.', 'ok');
            });
        });

        // Không cho gửi form khi ảnh đang tải dở; trước khi gửi đảm bảo tên các ô đúng chỉ số
        form.addEventListener('submit', function (e) {
            if (uploading > 0) {
                e.preventDefault();
                setMsg(photoHint, 'Ảnh đang tải lên, vui lòng đợi một chút rồi bấm lưu.', 'err');
                return;
            }
            refresh();
        });

        refresh();
    })();
</script>

<%@ include file="/WEB-INF/views/layouts/admin-footer.jsp" %>
