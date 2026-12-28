<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Tạo phiếu nhập</h1>
<form class="card" method="post" action="${ctx}/warehouse/receipts">
    <div class="row">
        <select name="type" id="type">
            <option value="PURCHASE">Nhập mua theo đợt</option>
            <option value="PRODUCTION">Sản xuất tại shop</option>
        </select>
        <input name="supplierName" id="supplier" maxlength="150" placeholder="Nhà cung cấp (bắt buộc khi nhập mua)">
        <input name="note" maxlength="500" placeholder="Ghi chú">
    </div>
    <div id="lines">
        <div class="row line">
            <select name="detailId" required>
                <option value="">-- Chọn sản phẩm / size --</option>
                <c:forEach var="v" items="${variants}">
                    <option value="${v.ProductDetailId}"><c:out value="${v.Sku}" /> - <c:out value="${v.ProductName}" /> - size ${v.Size} (còn ${v.StockQuantity})</option>
                </c:forEach>
            </select>
            <input type="number" name="quantity" min="1" step="1" placeholder="Số lượng" required>
            <input type="number" name="unitCost" min="1" step="1" placeholder="Giá nhập / giá thành 1 đôi" required>
            <button type="button" class="btn gray remove">×</button>
        </div>
    </div>
    <button type="button" class="btn gray" id="add">+ Thêm dòng</button>
    <button type="submit" class="btn">Gửi duyệt</button>
</form>
<script>
    var lines = document.getElementById('lines');
    document.getElementById('add').onclick = function () {
        var row = lines.firstElementChild.cloneNode(true);
        row.querySelectorAll('input, select').forEach(function (el) { el.value = ''; });
        lines.appendChild(row);
    };
    lines.onclick = function (e) {
        if (e.target.classList.contains('remove') && lines.children.length > 1) e.target.parentNode.remove();
    };
    document.getElementById('type').onchange = function () {
        document.getElementById('supplier').hidden = this.value === 'PRODUCTION';
    };
</script>
</div></main></body></html>
