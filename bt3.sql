

CREATE TABLE post (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);

-- 1. TỐI ƯU TÌM KIẾM BÀI ĐĂNG CÔNG KHAI THEO TỪ KHÓA

-- a. Tạo Expression Index với LOWER(content)
CREATE INDEX idx_post_lower_content 
ON post (LOWER(content));

-- b. So sánh hiệu suất trước và sau khi tạo chỉ mục
-- Trước:
EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE is_public = TRUE AND content ILIKE '%du lịch%';

-- Sau (dùng LOWER để tận dụng index):
EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE is_public = TRUE 
  AND LOWER(content) LIKE LOWER('%du lịch%');


-- 2. TỐI ƯU TRUY VẤN LỌC BÀI ĐĂNG THEO TAG

-- a. Tạo GIN Index cho cột tags
CREATE INDEX idx_post_tags_gin 
ON post USING GIN (tags);

-- b. Phân tích hiệu suất bằng EXPLAIN ANALYZE
EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE tags @> ARRAY['travel'];

-- 3. TỐI ƯU TÌM BÀI MỚI TRONG 7 NGÀY GẦN NHẤT

-- a. Tạo Partial Index cho bài viết công khai
CREATE INDEX idx_post_recent_public 
ON post (created_at DESC)
WHERE is_public = TRUE;

-- b. Kiểm tra hiệu suất với truy vấn
EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE is_public = TRUE 
  AND created_at >= NOW() - INTERVAL '7 days';


-- 4. PHÂN TÍCH CHỈ MỤC TỔNG HỢP (COMPOSITE INDEX)

-- a. Tạo Composite Index (user_id, created_at DESC)
CREATE INDEX idx_post_user_recent 
ON post (user_id, created_at DESC);

-- b. Kiểm tra hiệu suất khi người dùng xem “bài đăng gần đây của bạn bè”
EXPLAIN ANALYZE 
SELECT * FROM post 
WHERE user_id = 1
ORDER BY created_at DESC
LIMIT 10;

