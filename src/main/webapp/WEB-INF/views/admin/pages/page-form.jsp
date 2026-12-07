<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>

<c:set var="pageTitle" value="${empty form.id ? 'Thêm trang' : 'Sửa trang'}" />
<c:set var="adminMenu" value="pages" />
<c:set var="pageCss" value="pages/admin-pages.css" />
<%@ include file="/WEB-INF/views/layouts/admin-header.jsp" %>

        <nav class="pg-crumb" aria-label="Điều hướng">
            <a href="${ctx}/admin/pages">Trang nội dung</a>
            <span>/</span>
            <b>${empty form.id ? 'Thêm trang' : 'Sửa trang'}</b>
        </nav>

        <h1 class="page-title">${empty form.id ? 'Thêm trang mới' : 'Chỉnh sửa trang'}</h1>
        <p class="page-sub">Nội dung nhập ở đây sẽ hiện trên website và có link ở chân trang.</p>

        <c:if test="${not empty error}">
            <div class="alert err"><c:out value="${error}"/></div>
        </c:if>

        <form action="${ctx}/admin/pages/save" method="post" class="card pg-form-card" id="pageForm">
            <c:if test="${not empty form.id}">
                <input type="hidden" name="id" value="${form.id}">
            </c:if>

            <%-- ===== Mục 1: Thông tin ===== --%>
            <section class="pg-section" style="--i:0">
                <div class="pg-section-head">
                    <span class="pg-step">1</span>
                    <div>
                        <h2>Thông tin trang</h2>
                        <p>Tên trang và đường dẫn để khách truy cập.</p>
                    </div>
                </div>

                <div class="field">
                    <div class="label-row">
                        <label class="f" for="title">Tiêu đề <span class="req">*</span></label>
                        <span class="counter" id="titleCount">0/200</span>
                    </div>
                    <input type="text" id="title" name="title" maxlength="200" required autofocus
                           placeholder="VD: Chính sách bảo mật"
                           value="<c:out value='${form.title}'/>">
                </div>

                <div class="field">
                    <label class="f" for="slug">Đường dẫn <span class="opt">(tự tạo từ tiêu đề, có thể sửa)</span></label>
                    <div class="input-group">
                        <span class="input-prefix">/pages/</span>
                        <input type="text" id="slug" name="slug" maxlength="100"
                               placeholder="chinh-sach-bao-mat"
                               value="<c:out value='${form.slug}'/>">
                    </div>
                    <div class="hint">Link của trang: <code id="slugUrl"></code>. Đổi đường dẫn thì link cũ sẽ không dùng được nữa.</div>
                </div>
            </section>

            <%-- ===== Mục 2: Hiển thị ===== --%>
            <section class="pg-section" style="--i:1">
                <div class="pg-section-head">
                    <span class="pg-step">2</span>
                    <div>
                        <h2>Hiển thị</h2>
                        <p>Chọn vị trí ở footer và trạng thái của trang.</p>
                    </div>
                </div>

                <div class="field-row">
                    <div class="field">
                        <label class="f" for="footerGroup">Hiện ở footer</label>
                        <select id="footerGroup" name="footerGroup">
                            <option value="SERVICE" ${form.footerGroup == 'SERVICE' ? 'selected' : ''}>Cột "Dịch Vụ"</option>
                            <option value="POLICY" ${form.footerGroup == 'POLICY' ? 'selected' : ''}>Cột "Chính Sách"</option>
                            <option value="NONE" ${form.footerGroup == 'NONE' ? 'selected' : ''}>Không hiện ở footer</option>
                        </select>
                    </div>
                    <div class="field">
                        <label class="f" for="sortOrder">Thứ tự</label>
                        <input type="number" id="sortOrder" name="sortOrder" min="0" max="9999" step="1"
                               value="${empty form.sortOrder ? 0 : form.sortOrder}">
                        <div class="hint">Số nhỏ đứng trước.</div>
                    </div>
                </div>

                <div class="field">
                    <%-- Ô ẩn "_active": báo cho Spring biết checkbox có mặt trong form, bỏ tick thì mới lưu là false --%>
                    <input type="hidden" name="_active" value="on">
                    <label class="switch">
                        <input type="checkbox" name="active" value="true" ${empty form.id or form.active ? 'checked' : ''}>
                        <span class="switch-track"></span>
                        <span class="switch-text">
                            <b>Hiển thị cho khách xem</b>
                            <small>Tắt để ẩn trang (và link ở footer) mà không cần xóa.</small>
                        </span>
                    </label>
                </div>
            </section>

            <%-- ===== Mục 3: Nội dung ===== --%>
            <section class="pg-section" style="--i:2">
                <div class="pg-section-head">
                    <span class="pg-step">3</span>
                    <div>
                        <h2>Nội dung</h2>
                        <p>Viết nội dung chính của trang.</p>
                    </div>
                </div>

                <div class="field">
                    <div class="label-row">
                        <label class="f" for="content">Nội dung <span class="req">*</span></label>
                        <span class="counter" id="contentCount">0 ký tự</span>
                    </div>
                    <textarea id="content" name="content" required rows="18"
                              placeholder="## Điều kiện bảo hành&#10;- Sản phẩm còn hóa đơn.&#10;&#10;Đoạn văn bình thường viết như thế này."><c:out value="${form.content}"/></textarea>
                    <div class="hint">
                        Dòng bắt đầu bằng <code>## </code> là tiêu đề mục, bắt đầu bằng <code>- </code> là gạch đầu dòng.
                        Dòng trống để ngắt đoạn. Không cần viết HTML.
                    </div>
                </div>
            </section>

            <div class="form-actions">
                <a href="${ctx}/admin/pages" class="btn-cancel">Hủy</a>
                <button type="submit" class="btn-save" id="btnSave">
                    <span class="btn-label">${empty form.id ? 'Thêm trang' : 'Lưu thay đổi'}</span>
                </button>
            </div>
        </form>

<script>
    (function () {
        var base = '${ctx}/pages/';
        var title = document.getElementById('title');
        var slug = document.getElementById('slug');
        var url = document.getElementById('slugUrl');
        var content = document.getElementById('content');
        var titleCount = document.getElementById('titleCount');
        var contentCount = document.getElementById('contentCount');
        var form = document.getElementById('pageForm');
        var btnSave = document.getElementById('btnSave');
        var manual = slug.value.trim() !== '';

        // Tạo đường dẫn từ tiêu đề (bỏ dấu tiếng Việt)
        function make(s) {
            return s.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
                    .replace(/đ/g, 'd').replace(/Đ/g, 'd')
                    .toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
        }

        function showUrl() {
            var v = slug.value.trim() ? make(slug.value) : make(title.value);
            url.textContent = base + (v || '...');
        }

        function showCounts() {
            titleCount.textContent = title.value.length + '/200';
            titleCount.classList.toggle('warn', title.value.length >= 180);
            contentCount.textContent = content.value.length.toLocaleString('vi-VN') + ' ký tự';
        }

        title.addEventListener('input', function () {
            if (!manual) slug.value = make(title.value);
            showUrl();
            showCounts();
        });
        slug.addEventListener('input', function () {
            manual = slug.value.trim() !== '';
            showUrl();
        });
        content.addEventListener('input', showCounts);

        // Bấm lưu: đổi chữ nút, tránh bấm 2 lần
        form.addEventListener('submit', function () {
            btnSave.classList.add('loading');
            btnSave.querySelector('.btn-label').textContent = 'Đang lưu...';
            btnSave.disabled = true;
        });

        showUrl();
        showCounts();
    })();
</script>

<%@ include file="/WEB-INF/views/layouts/admin-footer.jsp" %>