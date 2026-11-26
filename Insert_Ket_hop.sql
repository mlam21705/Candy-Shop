-- =============================================
-- Insert_FullData.sql
-- 100 Products + 50 Orders + Full Data
-- =============================================
USE PRJ301_Assignment;
GO

------------------------------------------------
-- 1. CATEGORY
------------------------------------------------
IF NOT EXISTS (SELECT * FROM Category)
BEGIN
SET IDENTITY_INSERT Category ON;
INSERT INTO Category (categoryID, categoryName, status) VALUES
(1,N'Bánh Quy & Bánh Ngọt',1),
(2,N'Kẹo Cứng & Kẹo Mềm',1),
(3,N'Socola & Sô-cô-la',1),
(4,N'Bánh Kem & Bánh Sinh Nhật',1),
(5,N'Kẹo Dẻo & Thạch',1),
(6,N'Bánh Trung Thu & Bánh Nướng',1),
(7,N'Kẹo Trái Cây & Kẹo Ngọt',1),
(8,N'Đồ Ăn Vặt & Snack',1),
(9,N'Bánh Mì Ngọt & Donut',1),
(10,N'Kem & Sữa Chua Đông Lạnh',1);
SET IDENTITY_INSERT Category OFF;
END
GO

------------------------------------------------
-- 2. USERS
------------------------------------------------
IF NOT EXISTS (SELECT * FROM Users WHERE userName='admin')
BEGIN
INSERT INTO Users(fullName,userName,email,phone,password,address,roleID,isBanned,bombCount,status) VALUES
(N'Quản trị viên','admin','admin@banhkeo.com','0900000001',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','admin123'),2)),N'TP.HCM',1,0,0,1),
(N'Nhân viên kho','kho1','kho@banhkeo.com','0900000002',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','kho123'),2)),N'TP.HCM',3,0,0,1),
(N'Nguyễn Thị Lan','khach1','khach1@gmail.com','0900000003',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'Hà Nội',2,0,0,1),
(N'Trần Văn Minh','khach2','khach2@gmail.com','0900000004',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'Đà Nẵng',2,0,0,1),
(N'Lê Thị Hoa','khach3','khach3@gmail.com','0900000005',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'TP.HCM',2,0,0,1),
(N'Phạm Quốc Huy','khach4','khach4@gmail.com','0900000006',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'TP.HCM',2,0,0,1),
(N'Đỗ Thị Mai','khach5','khach5@gmail.com','0900000007',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'TP.HCM',2,0,0,1),
(N'Vũ Đức Thịnh','khach6','khach6@gmail.com','0900000008',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'TP.HCM',2,0,1,1),
(N'Hoàng Thị Yến','khach7','khach7@gmail.com','0900000009',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'TP.HCM',2,0,2,1),
(N'Bùi Văn Khoa','khach8','khach8@gmail.com','0900000010',
  LOWER(CONVERT(VARCHAR(64),HASHBYTES('SHA2_256','123456'),2)),N'TP.HCM',2,0,0,1);
END
GO

------------------------------------------------
-- 3. VOUCHER
------------------------------------------------
IF NOT EXISTS (SELECT * FROM Voucher)
BEGIN
INSERT INTO Voucher(code,discountAmount,minOrderValue,quantity,startDate,endDate,status) VALUES
('SALE20',20000,100000,50,'2026-01-01','2026-12-31',1),
('FREESHIP50',50000,300000,30,'2026-02-01','2026-06-30',1),
('NEWUSER15',15000,50000,100,'2026-01-01','2026-12-31',1);
END
GO

------------------------------------------------
-- 4. PRODUCTS (100) - MỘT INSERT DUY NHẤT
-- Lưu ý: dấu nháy đơn trong tên đã được escape thành ''
------------------------------------------------
IF NOT EXISTS (SELECT * FROM Products)
BEGIN
INSERT INTO Products(productName,description,price,costPrice,image,categoryID) VALUES
-- CATEGORY 1: Bánh Quy & Bánh Ngọt
(N'Bánh quy bơ Danisa hộp thiếc',N'Bánh quy bơ Đan Mạch thượng hạng, giòn tan, thơm béo, đóng hộp thiếc sang trọng.',85000,51000,'images/p1.jpg',1),
(N'Bánh quy kem Oreo vị socola',N'Bánh quy Oreo nhân kem vani kinh điển, vị socola đậm đà.',35000,21000,'images/p2.jpg',1),
(N'Bánh quy Marie Hải Hà',N'Bánh quy Marie giòn nhẹ, vị bơ sữa thanh tao, phù hợp mọi lứa tuổi.',25000,15000,'images/p3.jpg',1),
(N'Bánh quy hạnh nhân nướng mật ong',N'Bánh quy hạnh nhân nguyên hạt phủ mật ong, giòn thơm bổ dưỡng.',65000,39000,'images/p4.jpg',1),
(N'Bánh quy socola chip Chips Ahoy',N'Bánh quy mềm thơm chứa nhiều chip socola tan chảy trong miệng.',45000,27000,'images/p5.jpg',1),
(N'Bánh quy yến mạch trái cây sấy',N'Bánh quy yến mạch kết hợp nho khô, cranberry, bổ dưỡng tốt cho sức khỏe.',55000,33000,'images/p6.jpg',1),
(N'Bánh quy phô mai Cheez-It',N'Bánh quy phô mai Cheddar giòn mặn, đậm vị, ăn vặt lý tưởng.',50000,30000,'images/p7.jpg',1),
(N'Bánh quy dừa nướng Bibica',N'Bánh quy dừa nướng vàng thơm, ngọt nhẹ, đặc sản thương hiệu Việt.',40000,24000,'images/p8.jpg',1),
(N'Bánh quy bơ sữa Leibniz',N'Bánh quy bơ sữa Đức cao cấp, mỏng giòn, hương bơ quyến rũ.',75000,45000,'images/p9.jpg',1),
(N'Bánh quy hình thú Hello Panda',N'Bánh quy hình gấu trúc nhân kem socola và vani, yêu thích của trẻ em.',30000,18000,'images/p10.jpg',1),
-- CATEGORY 2: Kẹo Cứng & Kẹo Mềm
(N'Kẹo cứng Kopiko cà phê',N'Kẹo cứng hương cà phê thật sự, đậm vị espresso, giải tỏa cơn buồn ngủ.',20000,12000,'images/p11.jpg',2),
(N'Kẹo Alpenliebe vị dâu kem',N'Kẹo cứng Alpenliebe nhân dâu kem mềm tan, ngọt ngào khó cưỡng.',25000,15000,'images/p12.jpg',2),
(N'Kẹo cao su Mentos bạc hà',N'Kẹo cao su Mentos mát lạnh, hương bạc hà tươi mát, không đường.',15000,9000,'images/p13.jpg',2),
(N'Kẹo bong bóng Big Babol dâu',N'Kẹo bong bóng Big Babol ngọt thơm, thổi bong bóng siêu to.',10000,6000,'images/p14.jpg',2),
(N'Kẹo cao su Wrigley Doublemint',N'Kẹo cao su Wrigley hương bạc hà đôi, thơm mát hơi thở cả ngày.',15000,9000,'images/p15.jpg',2),
(N'Kẹo cứng chanh muối ớt',N'Kẹo cứng đặc sản vị chanh muối ớt, chua cay mặn ngọt hài hòa.',20000,12000,'images/p16.jpg',2),
(N'Kẹo toffee sữa Werther Original',N'Kẹo toffee sữa Đức, mềm béo tan chảy, hương caramel thơm lừng.',35000,21000,'images/p17.jpg',2),
(N'Kẹo mút Chupa Chups dâu',N'Kẹo mút Chupa Chups que vị dâu tươi, biểu tượng tuổi thơ.',10000,6000,'images/p18.jpg',2),
(N'Kẹo mềm kéo Mamba trái cây',N'Kẹo mềm kéo Mamba vị trái cây đa dạng, dai ngon, ngọt vừa.',30000,18000,'images/p19.jpg',2),
(N'Kẹo bạc hà Halls Extra Strong',N'Kẹo bạc hà Halls siêu mát, thông mũi tức thì, hương menthol mạnh.',20000,12000,'images/p20.jpg',2),
-- CATEGORY 3: Socola & Sô-cô-la
(N'Socola đen Meiji 72% cacao',N'Socola đen Meiji nguyên chất 72% cacao, đắng nhẹ thơm sâu, tốt cho sức khỏe.',55000,33000,'images/p21.jpg',3),
(N'KitKat vani 4 thanh',N'Bánh socola KitKat vani giòn tan, lớp wafer xốp phủ socola sữa.',25000,15000,'images/p22.jpg',3),
(N'Socola trắng Milka Alpine Milk',N'Socola trắng Milka sữa Alpine mịn ngọt, tan chảy ngay trên đầu lưỡi.',65000,39000,'images/p23.jpg',3),
(N'Socola hạnh nhân Cadbury Almond',N'Socola sữa Cadbury nguyên miếng với hạnh nhân rang giòn bùi bùi.',75000,45000,'images/p24.jpg',3),
(N'Ferrero Rocher hộp 16 viên',N'Socola Ferrero Rocher hạt phỉ vàng sang trọng, hộp quà tặng cao cấp.',150000,90000,'images/p25.jpg',3),
(N'Socola M&M vị lạc nhân',N'Kẹo socola M&M nhiều màu nhân lạc rang, giòn vui nhộn.',45000,27000,'images/p26.jpg',3),
(N'Snickers nhân lạc caramel',N'Snickers kết hợp lạc rang, caramel và nougat phủ socola sữa, no lâu.',25000,15000,'images/p27.jpg',3),
(N'Twix caramel socola',N'Bánh quy Twix phủ caramel và socola sữa, thanh đôi siêu ngon.',25000,15000,'images/p28.jpg',3),
(N'Toblerone tam giác mật ong hạnh nhân',N'Socola Toblerone Thụy Sĩ hình tam giác, nhân mật ong và hạnh nhân.',85000,51000,'images/p29.jpg',3),
(N'Socola đen Lindt 90% cacao',N'Socola đen Lindt Excellence 90%, vị đắng cao cấp dành cho tín đồ cacao.',120000,72000,'images/p30.jpg',3),
-- CATEGORY 4: Bánh Kem & Bánh Sinh Nhật
(N'Bánh kem sinh nhật vani tươi',N'Bánh kem sinh nhật lớp vani thơm mịn, trang trí hoa kem tươi sang trọng.',250000,150000,'images/p31.jpg',4),
(N'Bánh kem socola Belgian',N'Bánh kem socola Bỉ đậm đà, ganache mịn, dành cho người yêu socola.',280000,168000,'images/p32.jpg',4),
(N'Bánh kem dâu tây tươi',N'Bánh kem sponge mềm mịn phủ kem tươi và dâu tây tươi nguyên quả.',300000,180000,'images/p33.jpg',4),
(N'Bánh kem trà xanh matcha Nhật',N'Bánh kem matcha Uji Nhật Bản vị đắng nhẹ thanh tao, lớp kem nhẹ.',320000,192000,'images/p34.jpg',4),
(N'Hộp 6 cupcake mix vị',N'Hộp 6 cupcake đa vị: vani, socola, dâu, phô mai, matcha, caramel.',150000,90000,'images/p35.jpg',4),
(N'Bánh kem Tiramisu cà phê',N'Bánh Tiramisu lớp mascarpone kem cà phê espresso đậm đà, phủ cacao.',350000,210000,'images/p36.jpg',4),
(N'Bánh fondant tạo hình nhân vật',N'Bánh fondant 3D tạo hình nhân vật theo yêu cầu, bắt mắt sáng tạo.',450000,270000,'images/p37.jpg',4),
(N'Bánh kem khoai môn taro',N'Bánh kem khoai môn tím tự nhiên, ngọt bùi, màu tím ấn tượng.',270000,162000,'images/p38.jpg',4),
(N'Bánh mousse chanh leo passion',N'Bánh mousse chanh leo chua ngọt, lớp jelly trong vắt, thanh mát.',280000,168000,'images/p39.jpg',4),
(N'Bánh cuộn roll socola kem',N'Bánh bông lan cuộn socola nhân kem tươi, mềm xốp, dễ ăn.',180000,108000,'images/p40.jpg',4),
-- CATEGORY 5: Kẹo Dẻo & Thạch
(N'Kẹo dẻo gấu Haribo Gold Bears',N'Kẹo dẻo gấu Haribo Đức đa vị trái cây, dai ngon, icon kẹo dẻo thế giới.',45000,27000,'images/p41.jpg',5),
(N'Kẹo dẻo trái cây Trolli Worms',N'Kẹo dẻo hình sâu Trolli vị chua ngọt, đa màu sắc vui mắt.',35000,21000,'images/p42.jpg',5),
(N'Thạch rau câu trái cây hỗn hợp',N'Thạch rau câu đa màu vị xoài, dâu, cam, mít, bổ sung vitamin thiên nhiên.',25000,15000,'images/p43.jpg',5),
(N'Kẹo dẻo Happy Colas',N'Kẹo dẻo hình lon cola Haribo vị cola hấp dẫn, phủ đường li ti.',40000,24000,'images/p44.jpg',5),
(N'Thạch pudding sữa Konjac',N'Thạch Konjac pudding sữa ít calo, dẻo dai thú vị, không chất bảo quản.',20000,12000,'images/p45.jpg',5),
(N'Kẹo dẻo hình thú Zoo Haribo',N'Kẹo dẻo hình các loài thú đáng yêu, nhiều vị, trẻ em siêu thích.',30000,18000,'images/p46.jpg',5),
(N'Thạch nha đam nguyên miếng',N'Thạch nha đam tươi nguyên miếng, đẹp da mát gan, vị thanh nhẹ.',25000,15000,'images/p47.jpg',5),
(N'Kẹo dẻo chua Sour Patch Kids',N'Kẹo dẻo chua Sour Patch phủ đường chua, ngọt sau chua, nghiện không thể dừng.',35000,21000,'images/p48.jpg',5),
(N'Thạch vải hương tươi tự nhiên',N'Thạch vải nguyên quả, ngọt thanh tự nhiên, giải nhiệt mùa hè.',20000,12000,'images/p49.jpg',5),
(N'Kẹo dẻo xoài cát Hòa Lộc',N'Kẹo dẻo xoài cát Hòa Lộc vị thật sắc nét, dẻo dai đậm đặc.',30000,18000,'images/p50.jpg',5),
-- CATEGORY 6: Bánh Trung Thu & Bánh Nướng
(N'Bánh trung thu thập cẩm Kinh Đô',N'Bánh trung thu nhân thập cẩm truyền thống Kinh Đô, vàng giòn thơm ngon.',85000,51000,'images/p51.jpg',6),
(N'Bánh trung thu nhân đậu xanh',N'Bánh trung thu nhân đậu xanh sầu riêng mịn ngọt, vỏ vàng bóng đẹp.',80000,48000,'images/p52.jpg',6),
(N'Bánh trung thu nhân hạt sen',N'Bánh trung thu nhân hạt sen nguyên hạt, bổ dưỡng thanh tịnh truyền thống.',95000,57000,'images/p53.jpg',6),
(N'Bánh trung thu sầu riêng Musang King',N'Bánh trung thu nhân sầu riêng Musang King cao cấp, béo ngậy đậm đà.',110000,66000,'images/p54.jpg',6),
(N'Bánh nướng trà xanh matcha',N'Bánh nướng vỏ mỏng nhân trà xanh đậu đỏ, hương matcha thanh tao.',75000,45000,'images/p55.jpg',6),
(N'Bánh trung thu socola Belgium',N'Bánh trung thu nhân socola Bỉ nguyên chất, lớp vỏ cacao sang trọng.',90000,54000,'images/p56.jpg',6),
(N'Bánh nướng nhân phô mai cream cheese',N'Bánh nướng nhân phô mai kem béo ngậy, vỏ giòn vàng ươm hấp dẫn.',70000,42000,'images/p57.jpg',6),
(N'Hộp bánh trung thu 4 chiếc Kinh Đô',N'Hộp bánh trung thu cao cấp 4 chiếc nhân hỗn hợp, hộp thiếc quà tặng.',350000,210000,'images/p58.jpg',6),
(N'Bánh trung thu lá dứa dừa',N'Bánh trung thu vỏ lá dứa nhân dừa non thơm mát, đặc sản miền Nam.',85000,51000,'images/p59.jpg',6),
(N'Hộp bánh trung thu VIP 6 chiếc',N'Hộp bánh trung thu VIP 6 chiếc nhân cao cấp đặc biệt, quà biếu tặng.',450000,270000,'images/p60.jpg',6),
-- CATEGORY 7: Kẹo Trái Cây & Kẹo Ngọt
(N'Kẹo trái cây Skittles original',N'Kẹo Skittles 5 màu 5 vị trái cây nổi bật, cầu vồng vị trong miệng.',30000,18000,'images/p61.jpg',7),
(N'Kẹo kéo vị táo xanh',N'Kẹo kéo vị táo xanh chua ngọt, kéo dài vui tay không ngừng.',20000,12000,'images/p62.jpg',7),
(N'Kẹo nổ Pop Rocks dưa hấu',N'Kẹo nổ Pop Rocks vị dưa hấu, nổ tách tách trong miệng cực kỳ thú vị.',15000,9000,'images/p63.jpg',7),
(N'Kẹo bông gòn vani hồng',N'Kẹo bông gòn mềm mịn như mây vị vani và dâu tươi, tan ngay đầu lưỡi.',25000,15000,'images/p64.jpg',7),
(N'Kẹo trái cây Starburst gói lớn',N'Kẹo Starburst vuông mềm vị trái cây nhiệt đới, mỗi viên một vị khác nhau.',30000,18000,'images/p65.jpg',7),
(N'Kẹo Jolly Rancher vị nho',N'Kẹo Jolly Rancher cứng vị nho đậm đà, màu tím quyến rũ ngọt lâu.',25000,15000,'images/p66.jpg',7),
(N'Kẹo mút hình mặt cười',N'Kẹo mút que hình mặt cười nhiều màu, vị dâu cam xoài siêu ngọt.',10000,6000,'images/p67.jpg',7),
(N'Kẹo dẻo Fruit Pastilles trái cây',N'Kẹo dẻo Fruit Pastilles vị trái cây Anh Quốc, chua nhẹ phủ đường tinh.',35000,21000,'images/p68.jpg',7),
(N'Kẹo sữa dê Lucky Star',N'Kẹo sữa dê Lucky Star mềm béo, tan chảy, thơm sữa nguyên chất tự nhiên.',15000,9000,'images/p69.jpg',7),
(N'Kẹo me chua cay muối ớt',N'Kẹo me chua cay mặn ngọt đặc trưng, vị đậm đà của quê hương.',20000,12000,'images/p70.jpg',7),
-- CATEGORY 8: Đồ Ăn Vặt & Snack
(N'Snack khoai tây Pringles Sour Cream',N'Snack khoai tây Pringles vị kem chua hành, giòn đều, lon hình trụ đặc trưng.',55000,33000,'images/p71.jpg',8),
(N'Bắp rang bơ caramel vàng ươm',N'Bắp rang bơ caramel vàng ươm, ngọt giòn, hương bơ quyến rũ không thể cưỡng.',35000,21000,'images/p72.jpg',8),
(N'Snack mực nướng tẩm gia vị',N'Snack mực nướng cay ngọt tẩm gia vị đặc biệt, giòn dai đậm đà.',25000,15000,'images/p73.jpg',8),
(N'Bánh phồng tôm Sa Giang',N'Bánh phồng tôm Sa Giang giòn xốp, thơm tôm đặc trưng, thương hiệu Việt.',20000,12000,'images/p74.jpg',8),
(N'Snack khoai lang vị phô mai',N'Snack khoai lang giòn tự nhiên phủ bột phô mai vàng, ít dầu ngon miệng.',30000,18000,'images/p75.jpg',8),
(N'Hạt điều rang muối W240 Bình Phước',N'Hạt điều W240 Bình Phước rang muối vừa, bùi béo tự nhiên, túi 500g.',85000,51000,'images/p76.jpg',8),
(N'Hạt hướng dương rang muối',N'Hạt hướng dương rang muối nhẹ, giòn bùi, nguồn vitamin E dồi dào.',25000,15000,'images/p77.jpg',8),
(N'Snack rong biển giòn laver',N'Snack rong biển Hàn Quốc nướng giòn vị muối mè, ít calo, healthy snack.',30000,18000,'images/p78.jpg',8),
(N'Bánh gạo lứt mè đen ăn kiêng',N'Bánh gạo lứt mè đen không đường, giòn nhẹ, thân thiện người ăn kiêng.',40000,24000,'images/p79.jpg',8),
(N'Snack khoai tây Lays vị BBQ',N'Snack khoai tây Lays vị BBQ khói, mỏng giòn, hương khói đặc trưng.',25000,15000,'images/p80.jpg',8),
-- CATEGORY 9: Bánh Mì Ngọt & Donut
(N'Bánh mì ngọt nhân kem vani',N'Bánh mì ngọt mềm xốp nhân kem vani béo ngậy, ăn sáng hoặc ăn vặt đều ngon.',15000,9000,'images/p81.jpg',9),
(N'Donut phủ đường sắc màu',N'Donut vòng tròn chiên vàng phủ đường nhiều màu, ngọt mềm hấp dẫn.',20000,12000,'images/p82.jpg',9),
(N'Bánh mì ngọt nhân socola Nutella',N'Bánh mì ngọt mềm mịn nhân Nutella socola phỉ, ngọt béo mê hoặc.',18000,10800,'images/p83.jpg',9),
(N'Donut nhân mứt dâu Boston cream',N'Donut nhân mứt dâu tươi phủ chocolate glaze, Boston cream kinh điển.',22000,13200,'images/p84.jpg',9),
(N'Bánh brioche bơ Pháp',N'Bánh brioche Pháp mềm xốp béo ngậy, hương bơ Normandy chính gốc.',35000,21000,'images/p85.jpg',9),
(N'Bánh mì ngọt nhân đậu đỏ Nhật',N'Bánh mì ngọt kiểu Nhật nhân đậu đỏ azuki ngọt bùi, mềm mịn tự nhiên.',15000,9000,'images/p86.jpg',9),
(N'Donut vòng phủ chocolate đen',N'Donut vòng bự phủ chocolate đen Bỉ bóng mượt, rắc chocolate chip.',25000,15000,'images/p87.jpg',9),
(N'Bánh mì ngọt nhân phô mai cream',N'Bánh mì ngọt nhân cream cheese béo ngậy, vỏ mềm vàng ươm thơm lừng.',18000,10800,'images/p88.jpg',9),
(N'Bánh cuộn quế Cinnabon',N'Bánh cuộn quế kinh điển, lớp quế caramel thơm ngào ngạt, kem phủ trắng mịn.',22000,13200,'images/p89.jpg',9),
(N'Donut nhân kem tươi dâu tây',N'Donut phủ kem tươi đánh bông và dâu tây tươi nguyên quả, tươi mới hằng ngày.',25000,15000,'images/p90.jpg',9),
-- CATEGORY 10: Kem & Sữa Chua Đông Lạnh
(N'Kem cây vani Wall Paddle Pop',N'Kem cây vani Wall màu vàng kinh điển, mát lạnh ngọt ngào, giải nhiệt tức thì.',15000,9000,'images/p91.jpg',10),
(N'Kem thanh socola Magnum Almond',N'Kem Magnum nhân kem sữa phủ socola đen và hạnh nhân giòn, sang trọng.',35000,21000,'images/p92.jpg',10),
(N'Kem ốc quế Cornetto dâu',N'Kem ốc quế Cornetto vị dâu nhân sốt dâu, ốc giòn, thương hiệu quốc dân.',25000,15000,'images/p93.jpg',10),
(N'Sữa chua đông lạnh việt quất',N'Sữa chua đông lạnh việt quất tự nhiên, chua ngọt thanh mát, giàu probiotic.',20000,12000,'images/p94.jpg',10),
(N'Kem matcha đá bào Nhật Bản',N'Kem matcha Nhật Bản vị trà xanh Uji, đá bào mịn, ngọt đắng hài hòa.',30000,18000,'images/p95.jpg',10),
(N'Kem dừa cốt dừa Thái Lan',N'Kem dừa nguyên chất cốt dừa Thái Lan, béo thơm mát lạnh, không chất tạo màu.',15000,9000,'images/p96.jpg',10),
(N'Sữa chua đông lạnh dâu tây tươi',N'Sữa chua đông lạnh dâu tây, lớp sốt dâu tươi nguyên quả, ít đường tự nhiên.',20000,12000,'images/p97.jpg',10),
(N'Kem sandwich Choco Pie đông lạnh',N'Kem sandwich kẹp giữa hai lớp bánh Choco Pie, socola phủ ngoài mát lạnh.',25000,15000,'images/p98.jpg',10),
(N'Kem cốc caramel bơ muối',N'Kem cốc caramel bơ muối ngọt đắng mặn tinh tế, xu hướng kem cao cấp.',30000,18000,'images/p99.jpg',10),
(N'Kem sandwich bánh quy socola',N'Kem sandwich nhân kem vani kẹp giữa hai bánh quy socola, giòn mát ngon.',20000,12000,'images/p100.jpg',10);
END
GO

------------------------------------------------
-- 5. PRODUCT IMAGES
------------------------------------------------
INSERT INTO ProductImages(productID,imageUrl,isMain)
SELECT productID,image,1
FROM Products
WHERE NOT EXISTS (
    SELECT * FROM ProductImages WHERE ProductImages.productID = Products.productID
);
GO

------------------------------------------------
-- 6. PRODUCT VARIANTS
------------------------------------------------
INSERT INTO ProductVariants(productID,flavor,price,stock)
SELECT p.productID, f.flavor, p.price*f.multi, 100
FROM Products p
CROSS JOIN (VALUES (N'Vị gốc',1.0),(N'Socola',1.1),(N'Dâu tây',1.05)) f(flavor,multi)
WHERE NOT EXISTS (
    SELECT * FROM ProductVariants v WHERE v.productID=p.productID
);
GO

------------------------------------------------
-- 7. INVENTORY
------------------------------------------------
INSERT INTO Inventory(productID,stockQty,warehouseLocation,updatedBy)
SELECT productID, 200, N'Kho TP.HCM', 2
FROM Products
WHERE NOT EXISTS (
    SELECT * FROM Inventory WHERE Inventory.productID=Products.productID
);
GO

------------------------------------------------
-- 8. REVIEW
------------------------------------------------
INSERT INTO Review(userID,productID,rating,comment,adminReply,replyTime)
SELECT TOP 20
    u.userID, p.productID, 4+((u.userID+p.productID)%2),
    N'Sản phẩm rất ngon, đóng gói cẩn thận, giao hàng nhanh!',
    NULL, NULL
FROM Users u CROSS JOIN Products p
WHERE u.roleID = 2;
GO

------------------------------------------------
-- 9. CART
------------------------------------------------
INSERT INTO Cart(userID)
SELECT userID FROM Users
WHERE userID BETWEEN 3 AND 7
AND NOT EXISTS (SELECT * FROM Cart WHERE Cart.userID=Users.userID);
GO

------------------------------------------------
-- 10. CART ITEM
-- variantID NOT NULL: lấy variantID đầu tiên của product
------------------------------------------------
INSERT INTO CartItem(cartID,productID,variantID,quantity,unitPriceSnapshot)
SELECT
    c.cartID,
    p.productID,
    (SELECT TOP 1 v.variantID FROM ProductVariants v WHERE v.productID = p.productID ORDER BY v.variantID),
    2,
    p.price
FROM Cart c JOIN Products p ON p.productID <= 5
WHERE NOT EXISTS (
    SELECT * FROM CartItem ci WHERE ci.cartID = c.cartID AND ci.productID = p.productID
);
GO

------------------------------------------------
-- 11. ORDERS (50)
------------------------------------------------
IF NOT EXISTS (SELECT * FROM Orders)
BEGIN
INSERT INTO Orders(userID,orderCode,orderDate,shippingFee,totalAmount,status,adminLoss) VALUES
(3,'ORD001',DATEADD(DAY,-49,GETDATE()),25000,285000,N'Completed',0),
(3,'ORD002',DATEADD(DAY,-45,GETDATE()),25000,170000,N'Completed',0),
(3,'ORD003',DATEADD(DAY,-40,GETDATE()),0,350000,N'Shipped',0),
(3,'ORD004',DATEADD(DAY,-30,GETDATE()),25000,120000,N'Cancelled',0),
(3,'ORD005',DATEADD(DAY,-15,GETDATE()),25000,455000,N'Processing',0),
(3,'ORD006',DATEADD(DAY,-5,GETDATE()),0,680000,N'Processing',0),
(4,'ORD007',DATEADD(DAY,-48,GETDATE()),25000,310000,N'Completed',0),
(4,'ORD008',DATEADD(DAY,-42,GETDATE()),25000,195000,N'Completed',0),
(4,'ORD009',DATEADD(DAY,-35,GETDATE()),25000,265000,N'Shipped',0),
(4,'ORD010',DATEADD(DAY,-28,GETDATE()),0,430000,N'Shipped',0),
(4,'ORD011',DATEADD(DAY,-20,GETDATE()),25000,155000,N'Bomb',25000),
(4,'ORD012',DATEADD(DAY,-8,GETDATE()),25000,220000,N'Processing',0),
(5,'ORD013',DATEADD(DAY,-47,GETDATE()),0,520000,N'Completed',0),
(5,'ORD014',DATEADD(DAY,-43,GETDATE()),25000,185000,N'Completed',0),
(5,'ORD015',DATEADD(DAY,-38,GETDATE()),25000,340000,N'Completed',0),
(5,'ORD016',DATEADD(DAY,-25,GETDATE()),0,760000,N'Shipped',0),
(5,'ORD017',DATEADD(DAY,-18,GETDATE()),25000,230000,N'Processing',0),
(5,'ORD018',DATEADD(DAY,-3,GETDATE()),25000,145000,N'Processing',0),
(6,'ORD019',DATEADD(DAY,-46,GETDATE()),25000,275000,N'Completed',0),
(6,'ORD020',DATEADD(DAY,-41,GETDATE()),0,450000,N'Completed',0),
(6,'ORD021',DATEADD(DAY,-36,GETDATE()),25000,165000,N'Shipped',0),
(6,'ORD022',DATEADD(DAY,-29,GETDATE()),25000,320000,N'Shipped',0),
(6,'ORD023',DATEADD(DAY,-22,GETDATE()),25000,195000,N'Bomb',25000),
(6,'ORD024',DATEADD(DAY,-12,GETDATE()),0,580000,N'Processing',0),
(7,'ORD025',DATEADD(DAY,-44,GETDATE()),25000,135000,N'Completed',0),
(7,'ORD026',DATEADD(DAY,-39,GETDATE()),25000,295000,N'Completed',0),
(7,'ORD027',DATEADD(DAY,-33,GETDATE()),0,660000,N'Completed',0),
(7,'ORD028',DATEADD(DAY,-27,GETDATE()),25000,210000,N'Shipped',0),
(7,'ORD029',DATEADD(DAY,-19,GETDATE()),25000,380000,N'Processing',0),
(7,'ORD030',DATEADD(DAY,-7,GETDATE()),25000,155000,N'Processing',0),
(8,'ORD031',DATEADD(DAY,-50,GETDATE()),25000,245000,N'Completed',0),
(8,'ORD032',DATEADD(DAY,-43,GETDATE()),0,500000,N'Completed',0),
(8,'ORD033',DATEADD(DAY,-37,GETDATE()),25000,175000,N'Completed',0),
(8,'ORD034',DATEADD(DAY,-31,GETDATE()),25000,290000,N'Shipped',0),
(8,'ORD035',DATEADD(DAY,-24,GETDATE()),25000,185000,N'Bomb',25000),
(8,'ORD036',DATEADD(DAY,-16,GETDATE()),0,420000,N'Processing',0),
(9,'ORD037',DATEADD(DAY,-49,GETDATE()),25000,315000,N'Completed',0),
(9,'ORD038',DATEADD(DAY,-44,GETDATE()),25000,225000,N'Completed',0),
(9,'ORD039',DATEADD(DAY,-38,GETDATE()),0,740000,N'Shipped',0),
(9,'ORD040',DATEADD(DAY,-26,GETDATE()),25000,160000,N'Cancelled',0),
(9,'ORD041',DATEADD(DAY,-14,GETDATE()),25000,495000,N'Processing',0),
(9,'ORD042',DATEADD(DAY,-4,GETDATE()),25000,270000,N'Processing',0),
(10,'ORD043',DATEADD(DAY,-47,GETDATE()),25000,195000,N'Completed',0),
(10,'ORD044',DATEADD(DAY,-40,GETDATE()),0,630000,N'Completed',0),
(10,'ORD045',DATEADD(DAY,-34,GETDATE()),25000,280000,N'Shipped',0),
(10,'ORD046',DATEADD(DAY,-23,GETDATE()),25000,345000,N'Shipped',0),
(10,'ORD047',DATEADD(DAY,-17,GETDATE()),25000,215000,N'Bomb',25000),
(10,'ORD048',DATEADD(DAY,-11,GETDATE()),0,480000,N'Processing',0),
(10,'ORD049',DATEADD(DAY,-6,GETDATE()),25000,175000,N'Processing',0),
(10,'ORD050',DATEADD(DAY,-1,GETDATE()),25000,390000,N'Processing',0);
END
GO

-- Cập nhật các cột receiver/payment từ Users (thêm vào schema mới)
UPDATE o SET
    paymentMethod = CASE WHEN o.orderID % 2 = 0 THEN N'COD' ELSE N'Banking' END,
    receiverName  = u.fullName,
    receiverPhone = u.phone,
    addressText   = u.address
FROM Orders o
JOIN Users u ON u.userID = o.userID
WHERE o.receiverName IS NULL;
GO

------------------------------------------------
-- 12. ORDER DETAIL
-- variantID nullable: lấy variantID đầu tiên tương ứng với product
------------------------------------------------
INSERT INTO OrderDetail(orderID,productID,variantID,unitPriceSnapshot,quantity,lineTotal)
SELECT
    o.orderID,
    p.productID,
    (SELECT TOP 1 v.variantID FROM ProductVariants v WHERE v.productID = p.productID ORDER BY v.variantID),
    p.price,
    2,
    p.price * 2
FROM Orders o JOIN Products p ON p.productID <= 3
WHERE NOT EXISTS (
    SELECT * FROM OrderDetail d
    WHERE d.orderID = o.orderID AND d.productID = p.productID
);
GO

-- Cập nhật subTotal từ OrderDetail
UPDATE Orders
SET subTotal = (
    SELECT ISNULL(SUM(lineTotal),0)
    FROM OrderDetail od WHERE od.orderID = Orders.orderID
);
GO

------------------------------------------------
-- 13. PAYMENT
------------------------------------------------
INSERT INTO Payment(orderID,method,status)
SELECT orderID,
       CASE WHEN orderID%2=0 THEN 'COD' ELSE 'Banking' END,
       CASE WHEN status=N'Completed' THEN 'Paid' ELSE 'Unpaid' END
FROM Orders
WHERE NOT EXISTS (SELECT * FROM Payment WHERE Payment.orderID=Orders.orderID);
GO

------------------------------------------------
-- 14. SHIPMENT
------------------------------------------------
INSERT INTO Shipment(orderID,carrierName,receiverName,receiverPhone,addressText,status,trackingNo)
SELECT
    o.orderID,
    CASE WHEN o.orderID%3=0 THEN N'Giao Hàng Nhanh'
         WHEN o.orderID%3=1 THEN N'Giao Hàng Tiết Kiệm'
         ELSE N'J&T Express' END,
    u.fullName,
    u.phone,
    u.address,
    CASE
        WHEN o.status IN (N'Shipped',N'Completed') THEN N'Shipping'
        WHEN o.status = N'Delivered'               THEN N'Delivered'
        ELSE N'Preparing'
    END,
    'TRK'+RIGHT('0000'+CAST(o.orderID AS VARCHAR),4)
FROM Orders o
JOIN Users u ON u.userID = o.userID
WHERE o.status NOT IN (N'Cancelled', N'Bomb')
  AND NOT EXISTS (SELECT * FROM Shipment WHERE Shipment.orderID=o.orderID);
GO

PRINT '=====================================';
PRINT 'DATA INSERTED SUCCESSFULLY';
PRINT '100 san pham thuc te da duoc them';
PRINT '50 don hang thuc te da duoc them';
PRINT '=====================================';