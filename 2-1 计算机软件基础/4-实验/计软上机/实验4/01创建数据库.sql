CREATE DATABASE DataBaseEG_19373176
ON PRIMARY
(
Name=DataBaseEG_data,
Filename="D:\SQL\DBEG_data.mdf",
Size=8MB,
Maxsize=unlimited,
Filegrowth=10%
)
LOG ON
(
Name=DataBaseEG_log,
Filename="D:\SQL\DBEG_log.ldf",
Size=3MB,
Maxsize=50MB,
FileGrowth=2MB
)