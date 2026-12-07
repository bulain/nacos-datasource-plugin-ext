/*
 * Nacos 3.2.3 -> 3.3.1 升级脚本（人大金仓 Kingbase）
 * 执行前请先备份数据库，脚本只需执行一次。
 * 说明：encrypted_data_key 保持可空（本插件既有修复）。
 */

/******************************************/
/* 1. permissions.resource 由 varchar(128) 加宽到 varchar(512) */
/******************************************/
ALTER TABLE permissions ALTER COLUMN resource TYPE varchar(512);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_document   */
/******************************************/
create table ai_resource_search_document (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  namespace_id varchar(128) not null default '',
  resource_type varchar(32) not null,
  resource_name varchar(256) not null,
  resource_version varchar(64) not null,
  display_name varchar(256) not null,
  c_desc varchar(2048),
  tags text,
  capabilities text,
  representative_queries text,
  metadata text,
  source_digest varchar(64) not null,
  status varchar(32) not null,
  generate_mode varchar(32) not null,
  primary key (id)
);
create unique index uk_search_document_resource_version on ai_resource_search_document (namespace_id,resource_type,resource_name,resource_version);
create index idx_search_document_type_status on ai_resource_search_document (namespace_id,resource_type,status,resource_name,id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_chunk   */
/******************************************/
create table ai_resource_search_chunk (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  document_id bigint not null,
  namespace_id varchar(128) not null default '',
  resource_type varchar(32) not null,
  resource_name varchar(256) not null,
  resource_version varchar(64) not null,
  chunk_type varchar(64) not null,
  chunk_text text not null,
  canonical_text text not null,
  language varchar(16),
  chunk_hash varchar(64) not null,
  metadata text,
  status varchar(32) not null,
  primary key (id)
);
create index idx_search_chunk_document on ai_resource_search_chunk (document_id);
create index idx_search_chunk_hash on ai_resource_search_chunk (chunk_hash);
create index idx_search_chunk_resource on ai_resource_search_chunk (namespace_id,resource_type,resource_name,resource_version);
create index idx_search_chunk_type_status on ai_resource_search_chunk (namespace_id,resource_type,status);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_task   */
/******************************************/
create table ai_resource_task (
  task_key varchar(64) not null,
  namespace_id varchar(128) not null default '',
  task_type varchar(64) not null,
  task_stage varchar(32) not null,
  status varchar(16) not null,
  task_payload text not null,
  task_result text,
  retry_count integer not null default 0,
  revision bigint not null default 1,
  lease_token bigint not null default 0,
  next_execute_at bigint not null,
  lease_expire_at bigint,
  last_error varchar(2000),
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  primary key (task_key)
);
create index idx_ai_resource_task_due on ai_resource_task (task_type,status,next_execute_at);
create index idx_ai_resource_task_lease on ai_resource_task (task_type,status,lease_expire_at);
