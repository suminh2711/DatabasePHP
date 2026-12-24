
<?php
require_once("../model/connect.php");

error_reporting(E_ALL);
ini_set('display_errors', 1);

// Thông báo xóa sản phẩm
if (isset($_GET['ps'])) {
    echo "<script>alert('Bạn đã xóa sản phẩm thành công!');</script>";
}

if (isset($_GET['pf'])) {
    echo "<script>alert('Không thể xóa sản phẩm!');</script>";
}

// Thông báo thêm sản phẩm
if (isset($_GET['addps'])) {
    echo "<script>alert('Bạn đã thêm sản phẩm thành công!');</script>";
}

if (isset($_GET['addpf'])) {
    echo "<script>alert('Thêm sản phẩm thất bại!');</script>";
}

// Lấy danh sách sản phẩm
$sql = "SELECT * FROM products ORDER BY id DESC";
$result = mysqli_query($conn, $sql);
?>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh sách sản phẩm</title>

    <link rel="stylesheet"
    href="https://cdn.jsdelivr.net/npm/bootstrap@3.4.1/dist/css/bootstrap.min.css">

    <!-- Kết nối CSS -->
    <link rel="stylesheet" href="../css/product-list.css">
</head>

<body>

<div class="container">

    <!-- Tiêu đề cố định -->
    <div class="page-title">

        <h1>Danh sách sản phẩm</h1>

        <a href="product-add.php" class="btn-add">
            + Thêm sản phẩm
        </a>

    </div>

    <!-- Tìm kiếm -->
    <div class="search-box">
        <input type="text"
               id="searchInput"
               placeholder="Tìm kiếm sản phẩm...">
    </div>

    <!-- Bảng sản phẩm -->
    <div class="table-wrapper">

        <table class="product-table" id="productTable">

            <thead>
                <tr>
                    <th>STT</th>
                    <th>Tên sản phẩm</th>
                    <th>Mã danh mục</th>
                    <th>Hình ảnh</th>
                    <th>Giá</th>
                    <th>Giảm giá</th>
                    <th>Chỉnh sửa</th>
                    <th>Xóa</th>
                </tr>
            </thead>

            <tbody>

                <?php
                if ($result && mysqli_num_rows($result) > 0) {

                    while ($row = mysqli_fetch_assoc($result)) {

                        if (empty($row['image'])) {
                            $thumbImage = "";
                        } else {
                            $thumbImage = "../" . $row['image'];
                        }
                ?>

                    <tr>

                        <td><?php echo $row['id']; ?></td>

                        <td>
                            <?php echo htmlspecialchars($row['name']); ?>
                        </td>

                        <td>
                            <?php echo $row['category_id']; ?>
                        </td>

                        <td>
                            <?php if (!empty($thumbImage)) { ?>

                                <img src="<?php echo htmlspecialchars($thumbImage); ?>"
                                     class="product-img"
                                     alt="Ảnh sản phẩm">

                            <?php } else { ?>

                                <span class="no-image">Chưa có ảnh</span>

                            <?php } ?>
                        </td>

                        <td class="price">
                            <?php echo number_format($row['price'], 0, ',', '.'); ?> đ
                        </td>

                        <td class="sale">
                            <?php echo $row['saleprice']; ?>%
                        </td>

                        <td>
                            <a href="product-edit.php?idProduct=<?php echo $row['id']; ?>"
                               class="action-btn btn-edit">
                                Sửa
                            </a>
                        </td>

                        <td>
                            <a href="product-delete.php?idProducts=<?php echo $row['id']; ?>"
                               class="action-btn btn-delete"
                               onclick="return confirm('Bạn có chắc chắn muốn xóa sản phẩm này không?')">
                                Xóa
                            </a>
                        </td>

                    </tr>

                <?php
                    }

                } else {
                ?>

                    <tr>
                        <td colspan="8" class="empty">
                            Chưa có sản phẩm nào!
                        </td>
                    </tr>

                <?php } ?>

            </tbody>

        </table>

    </div>

</div>

<!-- JavaScript tìm kiếm -->
<script>
document.getElementById("searchInput").addEventListener("keyup", function () {

    let keyword = this.value.toLowerCase();

    let rows = document.querySelectorAll("#productTable tbody tr");

    rows.forEach(function (row) {

        let content = row.innerText.toLowerCase();

        row.style.display = content.includes(keyword) ? "" : "none";

    });

});
</script>

</body>
</html>
