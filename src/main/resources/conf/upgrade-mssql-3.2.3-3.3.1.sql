/*
 * Nacos 3.2.3 -> 3.3.1 升级脚本（SQL Server）
 * 执行前请先备份数据库，脚本只需执行一次。
 * 说明：encrypted_data_key 保持可空（本插件既有修复）。
 */

/******************************************/
/* 1. permissions.resource 由 nvarchar(128) 加宽到 nvarchar(512) */
/*    唯一约束 uk_permissions_1 依赖该列，需先删除后重建          */
/******************************************/
ALTER TABLE permissions DROP CONSTRAINT uk_permissions_1;
ALTER TABLE permissions ALTER COLUMN resource nvarchar(512) NOT NULL;
ALTER TABLE permissions ADD CONSTRAINT uk_permissions_1 UNIQUE (role,resource,action);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_document   */
/******************************************/
CREATE TABLE ai_resource_search_document (
  id bigint NOT NULL identity,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  resource_type varchar(32) NOT NULL,
  resource_name nvarchar(256) NOT NULL,
  resource_version varchar(64) NOT NULL,
  display_name nvarchar(256) NOT NULL,
  c_desc nvarchar(2048),
  tags nvarchar(max),
  capabilities nvarchar(max),
  representative_queries nvarchar(max),
  metadata nvarchar(max),
  source_digest varchar(64) NOT NULL,
  status varchar(32) NOT NULL,
  generate_mode varchar(32) NOT NULL,
  constraint pk_airesourcesearchdocument_1 PRIMARY KEY (id),
  constraint uk_search_document_resource_version UNIQUE (namespace_id,resource_type,resource_name,resource_version)
);
CREATE INDEX idx_search_document_type_status ON ai_resource_search_document(namespace_id,resource_type,status,resource_name,id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_chunk   */
/******************************************/
CREATE TABLE ai_resource_search_chunk (
  id bigint NOT NULL identity,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  document_id bigint NOT NULL,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  resource_type varchar(32) NOT NULL,
  resource_name nvarchar(256) NOT NULL,
  resource_version varchar(64) NOT NULL,
  chunk_type varchar(64) NOT NULL,
  chunk_text nvarchar(max) NOT NULL,
  canonical_text nvarchar(max) NOT NULL,
  language varchar(16),
  chunk_hash varchar(64) NOT NULL,
  metadata nvarchar(max),
  status varchar(32) NOT NULL,
  constraint pk_airesourcesearchchunk_1 PRIMARY KEY (id)
);
CREATE INDEX idx_search_chunk_document ON ai_resource_search_chunk(document_id);
CREATE INDEX idx_search_chunk_hash ON ai_resource_search_chunk(chunk_hash);
CREATE INDEX idx_search_chunk_resource ON ai_resource_search_chunk(namespace_id,resource_type,resource_name,resource_version);
CREATE INDEX idx_search_chunk_type_status ON ai_resource_search_chunk(namespace_id,resource_type,status);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_task   */
/******************************************/
CREATE TABLE ai_resource_task (
  task_key varchar(64) NOT NULL,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  task_type varchar(64) NOT NULL,
  task_stage varchar(32) NOT NULL,
  status varchar(16) NOT NULL,
  task_payload nvarchar(max) NOT NULL,
  task_result nvarchar(max),
  retry_count int NOT NULL DEFAULT 0,
  revision bigint NOT NULL DEFAULT 1,
  lease_token bigint NOT NULL DEFAULT 0,
  next_execute_at bigint NOT NULL,
  lease_expire_at bigint,
  last_error nvarchar(2000),
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  constraint pk_airesourcetask_1 PRIMARY KEY (task_key)
);
CREATE INDEX idx_ai_resource_task_due ON ai_resource_task(task_type,status,next_execute_at);
CREATE INDEX idx_ai_resource_task_lease ON ai_resource_task(task_type,status,lease_expire_at);
