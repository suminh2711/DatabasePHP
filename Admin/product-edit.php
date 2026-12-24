
<?php
    // include 'header.php';
    require_once("../model/connect.php");
    error_reporting(2);

    // Chỉnh sửa sản phẩm
    if (isset($_GET['idProduct'])) {
        if (isset($_GET['es'])) {
            echo "<script type=\"text/javascript\">alert(\"Bạn đã sửa sản phẩm thành công!\");</script>";
        }

        if (isset($_GET['ef'])) {
            echo "<script type=\"text/javascript\">alert(\"Sửa sản phẩm thất bại!\");</script>";
        }
    }

    if (isset($_GET['idProduct'])) {
        $idProduct = $_GET['idProduct'];
        $sql = "SELECT * FROM products WHERE id = " . $idProduct;
        $result = mysqli_query($conn, $sql);
?>

<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@3.4.1/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="../css/product-edit.css">

<div id="page-wrapper" class="product-edit-page">
    <div class="container-fluid">
        <div class="row">
            <div class="col-lg-12">
                <h1 class="page-header">Chỉnh sửa sản phẩm</h1>
            </div>

            <div class="col-lg-7 product-form-container">
                <?php
                    if ($result) {
                        while ($row = mysqli_fetch_assoc($result)) {
                            $thumImage = "../" . $row['image'];
                ?>

                <form action="productedit-back.php?idProduct=<?php echo $row['id']; ?>"
                      method="POST" enctype="multipart/form-data">

                    <div class="form-group">
                        <label>Tên sản phẩm</label>
                        <input type="text" class="form-control" name="txtName"
                               value="<?php echo $row['name']; ?>" required>
                    </div>

                    <div class="form-group">
                        <label>Danh mục sản phẩm</label>
                        <select class="form-control" name="category">
                            <?php
                                $idCategory = $row['category_id'];
                                $sqlCategory = "SELECT * FROM categories WHERE id = $idCategory";
                                $resCategory = mysqli_query($conn, $sqlCategory);

                                while ($rowCa = mysqli_fetch_assoc($resCategory)) {
                            ?>
                                <option value="<?php echo $rowCa['id']; ?>">
                                    <?php echo $rowCa['name']; ?>
                                </option>
                            <?php
                                }

                                $sqlCate = "SELECT * FROM categories";
                                $resCate = mysqli_query($conn, $sqlCate);

                                while ($rowCate = mysqli_fetch_assoc($resCate)) {
                            ?>
                                <option value="<?php echo $rowCate['id']; ?>">
                                    <?php echo $rowCate['name']; ?>
                                </option>
                            <?php
                                }
                            ?>
                        </select>
                    </div>

                    <div class="form-group">
                        <label>Chọn hình ảnh sản phẩm</label>
                        <input type="file" class="form-control file-input" name="FileImage">

                        <div class="current-image">
                            <span>Hình ảnh hiện tại:</span>
                            <img src="<?php echo $thumImage; ?>" width="150" height="150"
                                 alt="Ảnh sản phẩm hiện tại">
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Mô tả sản phẩm</label>
                        <textarea class="form-control" rows="4"
                                  name="txtDescript"><?php echo $row['description']; ?></textarea>
                    </div>

                    <div class="row">
                        <div class="col-md-6 col-sm-6 col-xs-6">
                            <div class="form-group">
                                <label>Giá sản phẩm</label>
                                <input type="number" class="form-control" name="txtPrice"
                                       value="<?php echo $row['price']; ?>" required>
                            </div>
                        </div>

                        <div class="col-md-6 col-sm-6 col-xs-6">
                            <div class="form-group">
                                <label>Phần trăm giảm (nếu có)</label>
                                <input type="number" class="form-control" name="txtSalePrice"
                                       value="<?php echo $row['saleprice']; ?>" min="0" max="50">
                            </div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Số lượng sản phẩm</label>
                        <input type="number" class="form-control" name="txtNumber"
                               value="<?php echo $row['quantity']; ?>">
                    </div>

                    <div class="form-group">
                        <label>Từ khóa tìm kiếm</label>
                        <input class="form-control" name="txtKeyword"
                               value="<?php echo $row['keyword']; ?>">
                    </div>

                    <div class="form-group">
                        <label>Tình trạng sản phẩm</label>

                        <?php
                            // status = 0 còn hàng, 1 hết hàng
                            if ($row['status'] == 0) {
                        ?>
                            <label class="radio-inline">
                                <input name="status" value="0" type="radio" checked>
                                Còn hàng
                            </label>

                            <label class="radio-inline">
                                <input name="status" value="1" id="hide" type="radio">
                                Hết hàng
                            </label>
                        <?php
                            } else {
                        ?>
                            <label class="radio-inline">
                                <input name="status" value="0" type="radio">
                                Còn hàng
                            </label>

                            <label class="radio-inline">
                                <input name="status" value="1" id="hide" type="radio" checked>
                                Hết hàng
                            </label>
                        <?php
                            }
                        ?>
                    </div>

                    <div class="edit-actions">
                        <button type="submit" name="editProduct" class="btn btn-warning btn-lg">
                            Lưu thay đổi
                        </button>

                        <a href="product-list.php" class="btn-back-list">
                            ← Quay lại danh sách
                        </a>
                    </div>
                </form>

                <?php
                        }
                    }
                ?>
            </div>
        </div>
    </div>
</div>

<?php
    }
?>
