-- blocks_data 컬럼 추가 (블록 에디터 데이터 저장용)
-- 이 SQL을 실행하여 기존 templates 테이블에 blocks_data 컬럼을 추가하세요

ALTER TABLE templates 
ADD COLUMN blocks_data LONGTEXT COMMENT '블록 에디터 블록 데이터 (JSON)' 
AFTER is_active;
