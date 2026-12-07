/*
 * Nacos 2.5.3 -> 3.2.3 升级脚本（人大金仓 Kingbase）
 * 执行前请先备份数据库，脚本只需执行一次。
 */

/******************************************/
/* 1. gmt 时间列由 date 修正为 timestamp */
/******************************************/
ALTER TABLE config_info ALTER COLUMN gmt_create TYPE timestamp;
ALTER TABLE config_info ALTER COLUMN gmt_modified TYPE timestamp;
ALTER TABLE config_info ALTER COLUMN gmt_create SET DEFAULT localtimestamp;
ALTER TABLE config_info ALTER COLUMN gmt_modified SET DEFAULT localtimestamp;

ALTER TABLE group_capacity ALTER COLUMN gmt_create TYPE timestamp;
ALTER TABLE group_capacity ALTER COLUMN gmt_modified TYPE timestamp;
ALTER TABLE group_capacity ALTER COLUMN gmt_create SET DEFAULT localtimestamp;
ALTER TABLE group_capacity ALTER COLUMN gmt_modified SET DEFAULT localtimestamp;

ALTER TABLE his_config_info ALTER COLUMN gmt_create TYPE timestamp;
ALTER TABLE his_config_info ALTER COLUMN gmt_modified TYPE timestamp;
ALTER TABLE his_config_info ALTER COLUMN gmt_create SET DEFAULT localtimestamp;
ALTER TABLE his_config_info ALTER COLUMN gmt_modified SET DEFAULT localtimestamp;

ALTER TABLE tenant_capacity ALTER COLUMN gmt_create TYPE timestamp;
ALTER TABLE tenant_capacity ALTER COLUMN gmt_modified TYPE timestamp;
ALTER TABLE tenant_capacity ALTER COLUMN gmt_create SET DEFAULT localtimestamp;
ALTER TABLE tenant_capacity ALTER COLUMN gmt_modified SET DEFAULT localtimestamp;

/******************************************/
/* 2. config_info_gray 索引重命名，保持与 3.2.3 一致 */
/******************************************/
ALTER INDEX idx_configinfogray_2 RENAME TO idx_configinfogray_3;
ALTER INDEX idx_configinfogray_1 RENAME TO idx_configinfogray_2;

/******************************************/
/*   表名称 = pipeline_execution   */
/******************************************/
create table pipeline_execution (
  execution_id  varchar(64)  not null,
  resource_type varchar(32)  not null,
  resource_name varchar(256) not null,
  namespace_id  varchar(128),
  version       varchar(64),
  status        varchar(32)  not null,
  pipeline      text         not null,
  create_time   bigint       not null,
  update_time   bigint       not null,
  primary key (execution_id)
);

/******************************************/
/*   表名称 = ai_resource   */
/******************************************/
create table ai_resource (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  name varchar(256) not null,
  type varchar(32) not null,
  c_desc varchar(2048),
  status varchar(32),
  namespace_id varchar(128) not null default '',
  biz_tags varchar(1024),
  ext text,
  c_from varchar(256) not null default 'local',
  version_info text,
  meta_version bigint not null default 1,
  scope varchar(16) not null default 'PRIVATE',
  owner varchar(128) not null default '',
  download_count bigint not null default 0,
  primary key (id)
);
create unique index uk_airesource_1 on ai_resource (namespace_id,name,type,c_from);
create index idx_airesource_1 on ai_resource (name);
create index idx_airesource_2 on ai_resource (type);
create index idx_airesource_3 on ai_resource (gmt_modified);

/******************************************/
/*   表名称 = ai_resource_version   */
/******************************************/
create table ai_resource_version (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  type varchar(32) not null,
  author varchar(128),
  name varchar(256) not null,
  c_desc varchar(2048),
  status varchar(32) not null,
  version varchar(64) not null,
  namespace_id varchar(128) not null default '',
  storage text,
  publish_pipeline_info text,
  download_count bigint not null default 0,
  primary key (id)
);
create unique index uk_airesourceversion_1 on ai_resource_version (namespace_id,name,type,version);
create index idx_airesourceversion_1 on ai_resource_version (name);
create index idx_airesourceversion_2 on ai_resource_version (status);
create index idx_airesourceversion_3 on ai_resource_version (gmt_modified);
