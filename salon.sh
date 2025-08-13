#! /bin/bash

# 预设命令模版 PSQL
PSQL="psql --username=freecodecamp --dbname=salon -X -A -t -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

# 显示服务列表
LIST_SERVICES() {
  $PSQL "SELECT service_id || ') ' || name FROM services ORDER BY service_id;"
}

# 循环直到选到有效服务
while :; do  # : 是永真命令
  LIST_SERVICES
  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  [[ -n $SERVICE_NAME ]] && break  # 非空则跳出循环；-n 判断字符串长度是否大于0；在bash中 && 代表只有前面条件成立时，才执行后面的命令
  echo -e "\nI could not find that service. What would you like today?"
done

# 输入电话号码
echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

# 查询客户
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

# 新客户输入名字
if [[ -z $CUSTOMER_NAME ]]; then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')"
fi

# 输入预约时间
echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# 获取 customer_id
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

# 插入预约
$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"

# 输出确认
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
