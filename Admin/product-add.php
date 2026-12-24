
<meta charset="utf-8">
<?php
    // include 'header.php';
    require_once('../model/connect.php');
    error_reporting(2);

    if (isset($_GET['notimage'])) {
        $noimage = 'Vui lòng chọn hình ảnh hợp lệ!';
    } else {
        $noimage = '';
    }
?>

<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@3.4.1/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="../css/product-add.css">

<div id="page-wrapper" class="product-page">
    <div class="container-fluid">
        <div class="row">
            <div class="col-lg-12">
                <h1 class="page-header">Thêm sản phẩm</h1>
            </div>

            <div class="col-lg-7 product-form-container">
                <form action="productadd-back.php" method="POST" enctype="multipart/form-data">

                    <div class="form-group">
                        <label>Tên sản phẩm</label>
                        <input type="text" class="form-control" name="txtName"
                               placeholder="Nhập tên sản phẩm" required>
                    </div>

                    <div class="form-group">
                        <label>Danh mục sản phẩm</label>
                        <select class="form-control" name="category">
                            <?php
                                $sql = "SELECT * FROM categories";
                                $result = mysqli_query($conn, $sql);
                                if ($result) {
                                    while ($row = mysqli_fetch_assoc($result)) {
                            ?>
                                <option value="<?php echo $row['id']; ?>">
                                    <?php echo $row['name']; ?>
                                </option>
                            <?php
                                    }
                                }
                            ?>
                        </select>
                    </div>

                    <div class="row">
                        <div class="col-md-6 col-sm-6 col-xs-6">
                            <div class="form-group">
                                <label>Giá sản phẩm</label>
                                <input type="number" class="form-control" name="txtPrice"
                                       placeholder="Nhập giá sản phẩm" min="20000" required>
                            </div>
                        </div>

                        <div class="col-md-6 col-sm-6 col-xs-6">
                            <div class="form-group">
                                <label>Phần trăm giảm (nếu có)</label>
                                <input type="number" class="form-control" name="txtSalePrice"
                                       placeholder="Nhập phần trăm giảm" value="0" min="0" max="50">
                            </div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Số lượng sản phẩm</label>
                        <input type="number" class="form-control" name="txtNumber"
                               placeholder="Nhập số lượng sản phẩm" required>
                    </div>

                    <div class="form-group">
                        <label>Chọn hình ảnh sản phẩm</label>
                        <input type="file" class="form-control file-input" name="FileImage" required>
                        <span class="error-message"><?php echo $noimage; ?></span>
                    </div>

                    <div class="form-group">
                        <label>Từ khóa tìm kiếm</label>
                        <input class="form-control" name="txtKeyword"
                               placeholder="Nhập từ khóa tìm kiếm">
                    </div>

                    <div class="form-group">
                        <label>Mô tả sản phẩm</label>
                        <textarea class="form-control" rows="4" name="txtDescript"
                                  placeholder="Nhập mô tả sản phẩm"></textarea>
                    </div>

                    <div class="row form-actions">
                        <div class="col-md-6 col-sm-6 col-xs-6">
                            <button type="submit" name="addProduct"
                                    class="btn btn-warning btn-block btn-lg">
                                Thêm sản phẩm
                            </button>
                        </div>

                        <div class="col-md-6 col-sm-6 col-xs-6">
                            <button type="reset" class="btn btn-default btn-block btn-lg reset-button">
                                Thiết lập lại
                            </button>
                        </div>
                    </div>

                </form>
            </div>
        </div>
    </div>
</div>
