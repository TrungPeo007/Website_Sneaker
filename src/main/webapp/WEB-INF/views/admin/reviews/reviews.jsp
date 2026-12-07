<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <c:set var="ctx" value="${pageContext.request.contextPath}" scope="request" />
            <c:set var="pageTitle" value="Đánh Giá & Yêu Thích" scope="request" />
            <c:set var="adminMenu" value="reviews" scope="request" />
            <jsp:include page="/WEB-INF/views/layouts/admin-header.jsp" />
            <link rel="stylesheet" href="${ctx}/static/assets/css/admin/reviews/admin-reviews.css">
            <%-- Các ô ẩn giữ bộ lọc, dùng chung cho mọi form thao tác (ẩn/hiện, trả lời, sửa, xóa) --%>
                <c:set var="hid">
                    <input type="hidden" name="minReviews" value="${filter.minReviews}">
                    <input type="hidden" name="audience" value="${filter.audience}">
                    <input type="hidden" name="sort" value="${filter.sort}">
                    <input type="hidden" name="star" value="${filter.star}">
                    <input type="hidden" name="status" value="${filter.status}">
                    <input type="hidden" name="q" value="<c:out value='${filter.q}'/>">
                    <input type="hidden" name="page" value="${currentPage}">
                </c:set>

                <div class="rv-page">
                    <h1 class="rv-title">Đánh giá &amp; sản phẩm yêu thích</h1>

                    <c:if test="${not empty msg}">
                        <div class="rv-flash ok">
                            <c:out value="${msg}" />
                        </div>
                    </c:if>
                    <c:if test="${not empty error}">
                        <div class="rv-flash err">
                            <c:out value="${error}" />
                        </div>
                    </c:if>

                    <%--=====Thẻ thống kê=====--%>
                        <div class="rv-cards">
                            <div class="rv-card">
                                <div class="rv-num">${overview.VisibleReviews}</div>
                                <div class="rv-lbl">Lượt đánh giá (đang hiện)</div>
                            </div>
                            <div class="rv-card">
                                <div class="rv-num">${overview.TotalComments}</div>
                                <div class="rv-lbl">Lượt bình luận (có nội dung)</div>
                            </div>
                            <div class="rv-card">
                                <div class="rv-num">
                                    <fmt:formatNumber value="${overview.AvgRating}" pattern="0.0" /> ★
                                </div>
                                <div class="rv-lbl">Điểm trung bình toàn shop</div>
                            </div>
                            <div class="rv-card">
                                <div class="rv-num">${overview.RatedProducts}</div>
                                <div class="rv-lbl">Sản phẩm đã có đánh giá</div>
                            </div>
                            <div class="rv-card hot">
                                <div class="rv-num">${overview.FavoriteProducts}</div>
                                <div class="rv-lbl">Sản phẩm yêu thích
                                    <small>(từ
                                        <fmt:formatNumber value="${overview.FavoriteMinRating}" pattern="0.0" /> ★
                                        và ${overview.FavoriteMinReviews} đánh giá)
                                    </small>
                                </div>
                            </div>
                            <div class="rv-card">
                                <div class="rv-num">${overview.Unreplied}</div>
                                <div class="rv-lbl">Chưa trả lời · ${overview.HiddenReviews} đã ẩn</div>
                            </div>
                            <div class="rv-card ${overview.SpamSuspects > 0 ? 'warn' : ''}">
                                <div class="rv-num">${overview.SpamSuspects}</div>
                                <div class="rv-lbl">Đánh giá nghi spam
                                    <small>(1 tài khoản đánh giá 1 sản phẩm từ ${overview.SpamThreshold} lần)</small>
                                </div>
                            </div>
                        </div>

                        <%--=====Top sản phẩm=====--%>
                            <section class="rv-box">
                                <div class="rv-head">
                                    <h2>Top sản phẩm được yêu thích</h2>
                                    <form method="get" action="${ctx}/admin/reviews" class="rv-filter">
                                        <input type="hidden" name="star" value="${filter.star}">
                                        <input type="hidden" name="status" value="${filter.status}">
                                        <input type="hidden" name="q" value="<c:out value='${filter.q}'/>">
                                        <select name="sort" onchange="this.form.submit()">
                                            <option value="love" ${filter.sort=='love' ? 'selected' : '' }>Điểm yêu
                                                thích</option>
                                            <option value="reviews" ${filter.sort=='reviews' ? 'selected' : '' }>Nhiều
                                                đánh giá nhất</option>
                                            <option value="comments" ${filter.sort=='comments' ? 'selected' : '' }>Nhiều
                                                bình luận nhất</option>
                                            <option value="avg" ${filter.sort=='avg' ? 'selected' : '' }>Điểm TB cao
                                                nhất</option>
                                        </select>
                                        <select name="minReviews" onchange="this.form.submit()">
                                            <option value="1" ${filter.minReviews==1 ? 'selected' : '' }>Từ 1 đánh giá
                                            </option>
                                            <option value="3" ${filter.minReviews==3 ? 'selected' : '' }>Từ 3 đánh giá
                                            </option>
                                            <option value="5" ${filter.minReviews==5 ? 'selected' : '' }>Từ 5 đánh giá
                                            </option>
                                            <option value="10" ${filter.minReviews==10 ? 'selected' : '' }>Từ 10 đánh
                                                giá</option>
                                        </select>
                                        <select name="audience" onchange="this.form.submit()">
                                            <option value="" ${filter.audience=='' ? 'selected' : '' }>Tất cả đối tượng
                                            </option>
                                            <option value="ADULT" ${filter.audience=='ADULT' ? 'selected' : '' }>Người
                                                lớn</option>
                                            <option value="KIDS" ${filter.audience=='KIDS' ? 'selected' : '' }>Trẻ em
                                            </option>
                                        </select>
                                    </form>
                                </div>

                                <div class="rv-scroll">
                                    <table class="rv-table">
                                        <thead>
                                            <tr>
                                                <th>#</th>
                                                <th>Sản phẩm</th>
                                                <th>Điểm TB</th>
                                                <th>Đánh giá</th>
                                                <th>Bình luận</th>
                                                <th>Phân bố sao (5→1)</th>
                                                <th>Điểm yêu thích</th>
                                                <th>Gần nhất</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="p" items="${top}" varStatus="st">
                                                <tr>
                                                    <td><span
                                                            class="rv-rank r${st.index < 3 ? st.index + 1 : 0}">${st.index
                                                            + 1}</span></td>
                                                    <td>
                                                        <a class="rv-pname" href="${ctx}/products/${p.ProductId}"
                                                            target="_blank">
                                                            <c:out value="${p.ProductName}" />
                                                        </a>
                                                        <c:if test="${p.Favorite}"><span class="rv-fav">Yêu thích</span>
                                                        </c:if>
                                                        <div class="rv-sub">
                                                            <c:out value="${p.CategoryName}" />
                                                            · ${p.Audience == 'KIDS' ? 'Trẻ em' : 'Người lớn'}
                                                        </div>
                                                    </td>
                                                    <td><b>
                                                            <fmt:formatNumber value="${p.AvgRating}" pattern="0.0" /> ★
                                                        </b></td>
                                                    <td>${p.ReviewCount}</td>
                                                    <td>${p.CommentCount}</td>
                                                    <td>
                                                        <div class="rv-dist">
                                                            <c:if test="${p.ReviewCount > 0}">
                                                                <div title="5★: ${p.Star5}"><i
                                                                        style="--w:${p.Star5 * 100 / p.ReviewCount}%"></i>
                                                                </div>
                                                                <div title="4★: ${p.Star4}"><i
                                                                        style="--w:${p.Star4 * 100 / p.ReviewCount}%"></i>
                                                                </div>
                                                                <div title="3★: ${p.Star3}"><i
                                                                        style="--w:${p.Star3 * 100 / p.ReviewCount}%"></i>
                                                                </div>
                                                                <div title="2★: ${p.Star2}"><i
                                                                        style="--w:${p.Star2 * 100 / p.ReviewCount}%"></i>
                                                                </div>
                                                                <div title="1★: ${p.Star1}"><i
                                                                        style="--w:${p.Star1 * 100 / p.ReviewCount}%"></i>
                                                                </div>
                                                            </c:if>
                                                        </div>
                                                    </td>
                                                    <td><b>
                                                            <fmt:formatNumber value="${p.LoveScore}" pattern="0.00" />
                                                        </b></td>
                                                    <td class="rv-sub">
                                                        <fmt:formatDate value="${p.LastReviewAt}"
                                                            pattern="dd/MM/yyyy" />
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            <c:if test="${empty top}">
                                                <tr>
                                                    <td colspan="8" class="rv-empty">Chưa có sản phẩm nào đủ điều kiện.
                                                    </td>
                                                </tr>
                                            </c:if>
                                        </tbody>
                                    </table>
                                </div>
                                <p class="rv-note">Điểm yêu thích = điểm TB có trọng số: sản phẩm ít đánh giá được kéo
                                    về mức TB của shop,
                                    nên 1 đánh giá 5★ không vượt được sản phẩm có nhiều đánh giá tốt. Đánh giá bị ẩn
                                    không được tính.</p>
                            </section>

                            <%--=====Quản lý đánh giá=====--%>
                                <section class="rv-box" id="reviews">
                                    <div class="rv-head">
                                        <h2>Quản lý đánh giá <span class="rv-count">${totalRows}</span></h2>
                                        <form method="get" action="${ctx}/admin/reviews" class="rv-filter">
                                            <input type="hidden" name="minReviews" value="${filter.minReviews}">
                                            <input type="hidden" name="audience" value="${filter.audience}">
                                            <input type="hidden" name="sort" value="${filter.sort}">
                                            <select name="star" onchange="this.form.submit()">
                                                <option value="0" ${filter.star==0 ? 'selected' : '' }>Mọi số sao
                                                </option>
                                                <option value="5" ${filter.star==5 ? 'selected' : '' }>5 sao</option>
                                                <option value="4" ${filter.star==4 ? 'selected' : '' }>4 sao</option>
                                                <option value="3" ${filter.star==3 ? 'selected' : '' }>3 sao</option>
                                                <option value="2" ${filter.star==2 ? 'selected' : '' }>2 sao</option>
                                                <option value="1" ${filter.star==1 ? 'selected' : '' }>1 sao</option>
                                            </select>
                                            <select name="status" onchange="this.form.submit()">
                                                <option value="" ${filter.status=='' ? 'selected' : '' }>Mọi trạng thái
                                                </option>
                                                <option value="visible" ${filter.status=='visible' ? 'selected' : '' }>
                                                    Đang hiện</option>
                                                <option value="hidden" ${filter.status=='hidden' ? 'selected' : '' }>Đã
                                                    ẩn</option>
                                                <option value="unreplied" ${filter.status=='unreplied' ? 'selected' : ''
                                                    }>Chưa trả lời</option>
                                                <option value="spam" ${filter.status=='spam' ? 'selected' : '' }>Nghi
                                                    spam</option>
                                            </select>
                                            <input type="text" name="q" value="<c:out value='${filter.q}'/>"
                                                placeholder="Tìm sản phẩm / tài khoản / nội dung">
                                            <button type="submit" class="rv-btn">Tìm</button>
                                        </form>
                                    </div>

                                    <c:forEach var="r" items="${reviews}">
                                        <c:set var="isSpam" value="${r.SameCount >= overview.SpamThreshold}" />
                                        <article class="rv-item ${r.IsVisible ? '' : 'hidden'} ${isSpam ? 'spam' : ''}">
                                            <div class="rv-item-top">
                                                <div>
                                                    <b class="rv-stars">${r.Rating} ★</b>
                                                    <a class="rv-pname" href="${ctx}/products/${r.ProductId}"
                                                        target="_blank">
                                                        <c:out value="${r.ProductName}" />
                                                    </a>
                                                    <span class="rv-sub">·
                                                        <c:out value="${r.Username}" /> ·
                                                        <fmt:formatDate value="${r.CreatedAt}"
                                                            pattern="dd/MM/yyyy HH:mm" />
                                                        <c:if test="${r.UpdatedAt != null}"> (khách đã sửa)</c:if>
                                                    </span>
                                                </div>
                                                <span class="rv-tag ${r.IsVisible ? 'on' : 'off'}">${r.IsVisible ? 'Đang
                                                    hiện' : 'Đã ẩn'}</span>
                                            </div>

                                            <c:if test="${isSpam}">
                                                <div class="rv-spam">⚠ Tài khoản này đã đánh giá sản phẩm này
                                                    <b>${r.SameCount}</b> lần, nghi spam.</div>
                                            </c:if>

                                            <p class="rv-comment">
                                                <c:choose>
                                                    <c:when test="${empty r.Comment}"><i class="rv-sub">(Chỉ chấm sao,
                                                            không có bình luận)</i></c:when>
                                                    <c:otherwise>
                                                        <c:out value="${r.Comment}" />
                                                    </c:otherwise>
                                                </c:choose>
                                            </p>

                                            <%-- Sửa nội dung bình luận (không đổi số sao) --%>
                                                <details class="rv-edit">
                                                    <summary>Sửa nội dung bình luận</summary>
                                                    <form method="post" action="${ctx}/admin/reviews/edit"
                                                        class="rv-reply">
                                                        ${hid}
                                                        <input type="hidden" name="reviewId" value="${r.ReviewId}">
                                                        <textarea name="comment" rows="3" maxlength="1000"
                                                            placeholder="Nội dung bình luận (để trống = xóa chữ, giữ lại số sao)"><c:out value="${r.Comment}" /></textarea>
                                                        <button type="submit" class="rv-btn">Lưu nội dung</button>
                                                    </form>
                                                </details>

                                                <%-- Trả lời của shop --%>
                                                    <form method="post" action="${ctx}/admin/reviews/reply"
                                                        class="rv-reply">
                                                        ${hid}
                                                        <input type="hidden" name="reviewId" value="${r.ReviewId}">
                                                        <textarea name="reply" rows="2" maxlength="1000"
                                                            placeholder="Shop trả lời... (để trống rồi lưu = xóa câu trả lời)"><c:out value="${r.AdminReply}" /></textarea>
                                                        <button type="submit" class="rv-btn">Lưu trả lời</button>
                                                    </form>

                                                    <div class="rv-item-foot">
                                                        <c:if test="${r.AdminReply != null}">
                                                            <span class="rv-sub">Đã trả lời lúc
                                                                <fmt:formatDate value="${r.RepliedAt}"
                                                                    pattern="dd/MM/yyyy HH:mm" />
                                                            </span>
                                                        </c:if>

                                                        <div class="rv-actions">
                                                            <c:if test="${isSpam && r.IsVisible}">
                                                                <form method="post"
                                                                    action="${ctx}/admin/reviews/hide-same"
                                                                    onsubmit="return confirm('Ẩn TẤT CẢ đánh giá của tài khoản này cho sản phẩm này?');">
                                                                    ${hid}
                                                                    <input type="hidden" name="reviewId"
                                                                        value="${r.ReviewId}">
                                                                    <button type="submit" class="rv-btn warn">Ẩn hết của
                                                                        tài khoản này</button>
                                                                </form>
                                                            </c:if>

                                                            <form method="post"
                                                                action="${ctx}/admin/reviews/visibility">
                                                                ${hid}
                                                                <input type="hidden" name="reviewId"
                                                                    value="${r.ReviewId}">
                                                                <input type="hidden" name="visible"
                                                                    value="${!r.IsVisible}">
                                                                <button type="submit"
                                                                    class="rv-btn ${r.IsVisible ? 'danger' : ''}">${r.IsVisible
                                                                    ? 'Ẩn đánh giá' : 'Hiện lại'}</button>
                                                            </form>

                                                            <form method="post" action="${ctx}/admin/reviews/delete"
                                                                onsubmit="return confirm('Xóa hẳn đánh giá này? Không khôi phục được.');">
                                                                ${hid}
                                                                <input type="hidden" name="reviewId"
                                                                    value="${r.ReviewId}">
                                                                <button type="submit" class="rv-btn black">Xóa</button>
                                                            </form>
                                                        </div>
                                                    </div>
                                        </article>
                                    </c:forEach>
                                    <c:if test="${empty reviews}">
                                        <p class="rv-empty">Không có đánh giá nào khớp bộ lọc.</p>
                                    </c:if>

                                    <c:if test="${totalPages > 1}">
                                        <div class="rv-pager">
                                            <c:if test="${currentPage > 0}">
                                                <a class="rv-btn"
                                                    href="${ctx}/admin/reviews?${filter.queryWithoutPage}&page=${currentPage - 1}#reviews">←
                                                    Trước</a>
                                            </c:if>
                                            <span>Trang ${currentPage + 1} / ${totalPages}</span>
                                            <c:if test="${currentPage + 1 < totalPages}">
                                                <a class="rv-btn"
                                                    href="${ctx}/admin/reviews?${filter.queryWithoutPage}&page=${currentPage + 1}#reviews">Sau
                                                    →</a>
                                            </c:if>
                                        </div>
                                    </c:if>
                                </section>
                </div>

                <jsp:include page="/WEB-INF/views/layouts/admin-footer.jsp" />