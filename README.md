# aurora-latency-check

Aurora Global Databaseのネットワークレイテンシーをチェックするサンプルリポジトリです。

## 構成図

![aurora-global-database.drawio.png](./image/aurora-global-database.drawio.png)

## 1.クラウドリソース構築

```
cat <<EOF > terraform.tfvars
db_username=$DB_USERNAME
db_password=$DB_PASSWORD
EOF
```

```
terraform init;
terraform apply;
```

## 2.EC2接続

```
terraform output connection_summary;
```


## 3.レイテンシーテスト

```
cat <<EOF > .env
ENDPOINTS=(
    "cluster-name.XXXXXXXXXXXX.global.rds.amazonaws.com"
    "cluster-name.YYYYYYYYYYYY.ap-northeast-1.rds.amazonaws.com"
    "cluster-name.ZZZZZZZZZZZZ.ap-northeast-1.rds.amazonaws.com"
)

DB_USER="$DB_USERNAME"
DB_NAME="$DB_NAME"
PGPASSWORD="$PGPASSWORD"
EOF
```

```
chmod +x latency-test.sh;
./latency-test.sh
```
