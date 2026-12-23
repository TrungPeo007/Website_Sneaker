<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="${slide.id == 0 ? 'Thêm slide' : 'Sửa slide'}" scope="request"/>
<c:set var="adminMenu" value="banners" scope="request"/>
<jsp:include page="/WEB-INF/views/layouts/admin-header.jsp"/>
<link rel="stylesheet" href="${ctx}/static/assets/css/admin/banners/admin-banners.css">

<%--
    ADMIN > BANNER > thêm / sửa 1 slide, có khung xem trước ngay bên phải
    File: /WEB-INF/views/admin/banners/banner-slide-form.jsp  (view name: admin/banners/banner-slide-form)
--%>
<div class="bn-page">

    <div class="bn-head">
        <div>
            <h1>${slide.id == 0 ? 'Thêm slide mới' : 'Sửa slide'}</h1>
            <p>Điền nội dung bên trái, khung bên phải cho thấy slide sẽ trông như thế nào.</p>
        </div>
        <a href="${ctx}/admin/banners" class="bn-btn">Quay lại</a>
    </div>

    <c:if test="${not empty error}"><div class="bn-alert err"><c:out value="${error}"/></div></c:if>

    <form method="post" action="${ctx}/admin/banners/slides/save" enctype="multipart/form-data" id="slideForm">
        <input type="hidden" name="id" value="${slide.id}">
        <input type="hidden" name="_active" value="on">
        <input type="hidden" name="_imageFlip" value="on">

        <div class="bn-form-wrap">

            <div class="bn-card" style="margin:0">

                <%-- ===== Chữ ===== --%>
                <fieldset class="bn-fieldset">
                    <h3>Nội dung chữ</h3>
                    <div class="bn-row">
                        <div class="bn-field">
                            <label for="tag">Nhãn nhỏ phía trên tiêu đề</label>
                            <input class="bn-input" type="text" id="tag" name="tag" maxlength="60" value="<c:out value='${slide.tag}'/>" placeholder="Bộ sưu tập mới về">
                        </div>
                    </div>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="title1">Tiêu đề dòng 1 *</label>
                            <input class="bn-input" type="text" id="title1" name="title1" maxlength="80" value="<c:out value='${slide.title1}'/>" placeholder="Nâng niu" required>
                        </div>
                        <div class="bn-field">
                            <label for="title2">Tiêu đề dòng 2</label>
                            <input class="bn-input" type="text" id="title2" name="title2" maxlength="80" value="<c:out value='${slide.title2}'/>" placeholder="từng bước chân.">
                        </div>
                    </div>
                    <div class="bn-row">
                        <div class="bn-field">
                            <label for="subtitle">Mô tả ngắn</label>
                            <textarea class="bn-input" id="subtitle" name="subtitle" maxlength="300" placeholder="Một hai câu giới thiệu"><c:out value="${slide.subtitle}"/></textarea>
                        </div>
                    </div>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="tabLabel">Tên tab ở thanh chọn slide</label>
                            <input class="bn-input" type="text" id="tabLabel" name="tabLabel" maxlength="40" value="<c:out value='${slide.tabLabel}'/>" placeholder="Để trống = dùng tiêu đề dòng 1">
                        </div>
                        <div class="bn-field">
                            <label for="bigWord">Chữ khổng lồ phía sau giày</label>
                            <input class="bn-input" type="text" id="bigWord" name="bigWord" maxlength="12" value="<c:out value='${slide.bigWord}'/>" placeholder="KICKS">
                            <small>Ngắn (4 đến 6 chữ) nhìn đẹp nhất. Để trống thì không hiện.</small>
                        </div>
                    </div>
                </fieldset>

                <%-- ===== Nút ===== --%>
                <fieldset class="bn-fieldset">
                    <h3>Nút bấm</h3>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="btn1Text">Nút 1: chữ</label>
                            <input class="bn-input" type="text" id="btn1Text" name="btn1Text" maxlength="40" value="<c:out value='${slide.btn1Text}'/>" placeholder="Khám phá bộ sưu tập">
                        </div>
                        <div class="bn-field">
                            <label for="btn1Url">Nút 1: đường dẫn</label>
                            <input class="bn-input" type="text" id="btn1Url" name="btn1Url" maxlength="300" value="<c:out value='${slide.btn1Url}'/>" placeholder="/shop">
                        </div>
                    </div>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="btn2Text">Nút 2 (viền, không bắt buộc): chữ</label>
                            <input class="bn-input" type="text" id="btn2Text" name="btn2Text" maxlength="40" value="<c:out value='${slide.btn2Text}'/>" placeholder="Xem LookBook">
                        </div>
                        <div class="bn-field">
                            <label for="btn2Url">Nút 2: đường dẫn</label>
                            <input class="bn-input" type="text" id="btn2Url" name="btn2Url" maxlength="300" value="<c:out value='${slide.btn2Url}'/>" placeholder="/lookbooks">
                        </div>
                    </div>
                    <small style="color:#6B5D50;font-size:12px">Đường dẫn trong web bắt đầu bằng / (vd /shop, /shop?audience=KIDS, /blog). Trang ngoài thì dùng https://</small>
                </fieldset>

                <%-- ===== Hình ảnh ===== --%>
                <fieldset class="bn-fieldset">
                    <h3>Hình ảnh</h3>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="imageFile">Ảnh chính hoặc video *</label>
                            <input type="file" id="imageFile" name="imageFile" accept="image/*,video/mp4,video/webm">
                            <small>Chọn file mới để thay. Ảnh thường (PNG nền trong suốt là đẹp nhất), ảnh động GIF / WebP, hoặc video MP4 / WebM. Video và ảnh động tự chạy.</small>
                        </div>
                        <div class="bn-field">
                            <label for="imageUrl">Hoặc dùng đường dẫn / tên file</label>
                            <input class="bn-input" type="text" id="imageUrl" name="imageUrl" maxlength="500" value="<c:out value='${slide.imageUrl}'/>" placeholder="shoe-right.png">
                            <small>Tên file nằm trong static/assets/images, hoặc /static/... , hoặc https://...</small>
                        </div>
                    </div>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="bgFile">Ảnh hoặc video nền (không bắt buộc)</label>
                            <input type="file" id="bgFile" name="bgFile" accept="image/*,video/mp4,video/webm">
                            <small>Được làm mờ phía sau màu của slide. Video nền tự chạy, tắt tiếng, lặp lại.</small>
                        </div>
                        <div class="bn-field">
                            <label for="bgImageUrl">Hoặc đường dẫn ảnh / video nền</label>
                            <input class="bn-input" type="text" id="bgImageUrl" name="bgImageUrl" maxlength="500" value="<c:out value='${slide.bgImageUrl}'/>" placeholder="Để trống = không dùng ảnh nền">
                        </div>
                    </div>
                    <div class="bn-row c2">
                        <div class="bn-field">
                            <label for="imageRotate">Góc nghiêng của ảnh / video: <b id="rotVal">${slide.imageRotate}</b>°</label>
                            <input type="range" id="imageRotate" name="imageRotate" min="-45" max="45" step="1" value="${slide.imageRotate}">
                        </div>
                        <div class="bn-field">
                            <label class="bn-check" style="margin-top:22px">
                                <input type="checkbox" id="imageFlip" name="imageFlip" ${slide.imageFlip ? 'checked' : ''}>
                                Lật ngược ảnh (soi gương)
                            </label>
                        </div>
                    </div>
                </fieldset>

                <%-- ===== Màu + tem ===== --%>
                <fieldset class="bn-fieldset">
                    <h3>Màu sắc và tem tròn</h3>
                    <div class="bn-row c3">
                        <div class="bn-field">
                            <label for="colorDark">Nền tối</label>
                            <input type="color" id="colorDark" name="colorDark" value="${slide.colorDark}">
                        </div>
                        <div class="bn-field">
                            <label for="colorLight">Nền sáng hơn</label>
                            <input type="color" id="colorLight" name="colorLight" value="${slide.colorLight}">
                        </div>
                        <div class="bn-field">
                            <label for="colorAccent">Màu nhấn (nút, nhãn, tem)</label>
                            <input type="color" id="colorAccent" name="colorAccent" value="${slide.colorAccent}">
                        </div>
                    </div>
                    <!-- <div class="bn-row">
                        <div class="bn-field">
                            <label for="badgeText">Chữ chạy quanh tem tròn</label>
                            <input class="bn-input" type="text" id="badgeText" name="badgeText" maxlength="60" value="<c:out value='${slide.badgeText}'/>" placeholder="Giảm 200.000đ cho thành viên mới">
                            <small>Để trống thì không hiện tem. Nên dài khoảng 25 đến 40 ký tự cho vòng tròn đều đẹp.</small>
                        </div>
                    </div> -->
                </fieldset>

                <label class="bn-check">
                    <input type="checkbox" name="active" ${slide.active ? 'checked' : ''}>
                    Hiện slide này ở trang chủ
                </label>

                <div class="bn-form-actions">
                    <button type="submit" class="bn-btn primary">Lưu slide</button>
                    <a href="${ctx}/admin/banners" class="bn-btn">Hủy</a>
                </div>
            </div>

            <%-- ===== Xem trước ===== --%>
            <aside class="bn-preview-box">
                <h3>Xem trước</h3>
                <div class="bn-prev" id="pv"><%-- màu do render() trong script bên dưới gán từ các ô chọn màu --%>
                    <div class="pv-bg" id="pvBg"></div>
                    <video class="pv-bgvid" id="pvBgVid" muted loop playsinline></video>
                    <span class="pv-word" id="pvWord"></span>
                    <img id="pvImg" alt="">
                    <video class="pv-vid" id="pvVid" muted loop playsinline></video>
                    <div class="pv-text">
                        <span class="pv-tag" id="pvTag"></span>
                        <h4 id="pvT1"></h4>
                        <h4 id="pvT2"></h4>
                        <p class="pv-sub" id="pvSub"></p>
                        <span class="pv-btn" id="pvBtn"></span>
                    </div>
                </div>
                <p class="bn-preview-note">Đây chỉ là bản thu nhỏ để canh màu và chữ. Hiệu ứng chuyển slide chỉ chạy ở trang chủ thật.</p>
            </aside>

        </div>
    </form>
</div>

<script>
(function () {
    var CTX = '${ctx}';
    var $ = function (id) { return document.getElementById(id); };
    var pv = $('pv');
    var objectUrls = {};

    function resolve(u) {
        u = (u || '').trim();
        if (!u) return '';
        if (/^https?:/i.test(u)) return u;
        if (u.charAt(0) === '/') return CTX + u;
        return CTX + '/static/assets/images/' + u;
    }

    function hexToGlow(hex) {
        var m = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(hex);
        if (!m) return 'rgba(247,148,29,.36)';
        return 'rgba(' + parseInt(m[1], 16) + ',' + parseInt(m[2], 16) + ',' + parseInt(m[3], 16) + ',.36)';
    }

    /** Lấy nguồn xem trước: file vừa chọn (ưu tiên) hoặc đường dẫn gõ vào; cho biết là video hay ảnh. */
    function source(fileId, urlId) {
        var f = $(fileId).files && $(fileId).files[0];
        if (f) {
            if (objectUrls[fileId] && objectUrls[fileId].name !== f.name + f.size) URL.revokeObjectURL(objectUrls[fileId].url);
            if (!objectUrls[fileId] || objectUrls[fileId].name !== f.name + f.size) {
                objectUrls[fileId] = { name: f.name + f.size, url: URL.createObjectURL(f) };
            }
            return { src: objectUrls[fileId].url, video: /^video\//.test(f.type) };
        }
        var u = $(urlId).value;
        return { src: resolve(u), video: /\.(mp4|webm|ogv|m4v)(\?.*)?$/i.test(u || '') };
    }

    /** Gán nguồn cho thẻ video và cho chạy (đổi nguồn mới thì mới nạp lại). */
    function setVideo(el, src) {
        if (!src) { el.pause(); el.removeAttribute('src'); el.style.display = 'none'; return; }
        if (el.getAttribute('src') !== src) { el.setAttribute('src', src); }
        el.style.display = '';
        el.muted = true;
        var p = el.play();
        if (p && p.catch) p.catch(function () {});
    }

    function render() {
        pv.style.setProperty('--c1', $('colorDark').value);
        pv.style.setProperty('--c2', $('colorLight').value);
        pv.style.setProperty('--acc', $('colorAccent').value);
        pv.style.setProperty('--glow', hexToGlow($('colorAccent').value));

        $('pvTag').textContent = $('tag').value;
        $('pvTag').style.display = $('tag').value.trim() ? '' : 'none';
        $('pvT1').textContent = $('title1').value || 'Tiêu đề dòng 1';
        $('pvT2').textContent = $('title2').value;
        $('pvSub').textContent = $('subtitle').value;
        $('pvBtn').textContent = $('btn1Text').value;
        $('pvBtn').style.display = $('btn1Text').value.trim() ? '' : 'none';
        $('pvWord').textContent = $('bigWord').value;

        var rot = parseInt($('imageRotate').value, 10) || 0;
        $('rotVal').textContent = rot;
        var tf = 'translateY(-50%) rotate(' + rot + 'deg)' + ($('imageFlip').checked ? ' scaleX(-1)' : '');

        // Ảnh chính: ảnh (kể cả GIF / WebP động) hoặc video
        var main = source('imageFile', 'imageUrl');
        var img = $('pvImg'), vid = $('pvVid');
        if (main.video) {
            img.style.display = 'none';
            setVideo(vid, main.src);
            vid.style.transform = tf;
        } else {
            setVideo(vid, '');
            if (img.getAttribute('src') !== main.src) img.setAttribute('src', main.src);
            img.style.display = main.src ? '' : 'none';
            img.style.transform = tf;
        }

        // Nền: ảnh hoặc video
        var bg = source('bgFile', 'bgImageUrl');
        if (bg.video) {
            $('pvBg').style.backgroundImage = 'none';
            setVideo($('pvBgVid'), bg.src);
        } else {
            setVideo($('pvBgVid'), '');
            $('pvBg').style.backgroundImage = bg.src ? 'url("' + bg.src + '")' : 'none';
        }
    }

    ['tag', 'title1', 'title2', 'subtitle', 'btn1Text', 'bigWord', 'imageUrl', 'bgImageUrl',
     'imageRotate', 'imageFlip', 'imageFile', 'bgFile', 'colorDark', 'colorLight', 'colorAccent'
    ].forEach(function (id) {
        $(id).addEventListener('input', render);
        $(id).addEventListener('change', render);
    });

    render();
})();
</script>

<jsp:include page="/WEB-INF/views/layouts/admin-footer.jsp"/>
