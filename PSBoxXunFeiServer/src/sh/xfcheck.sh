#!/bin/bash
Pass=0


LIST=("qwen3-30b-a3b=qwen3-30b-a3b=1025" "qwen3-32b=qwen3-32b=1025" "deepseek-r1-0528-qwen3-8b=deepseek-r1-0528-qwen3-8b=1025" "deepseek-r1-distill-qwen-14b=deepseek-r1-distill-qwen-14b=2025")
QUESTION="你好，你是谁？"
# 遍历数组元素
for ITEM in "${LIST[@]}"; do

	DOCKERNAME=$(echo $ITEM | awk -F '=' '{print $1}')
	MODELNAME=$(echo $ITEM | awk -F '=' '{print $2}')
	PORT=$(echo $ITEM | awk -F '=' '{print $3}')
	echo "开始$MODELNAME模型测试,容器:$DOCKERNAME,问题:$QUESTION,端口:$PORT"
	echo "停止所有容器..."
	docker stop $(docker ps -aq) > /dev/null 2>&1
	echo "启动容器$DOCKERNAME..."
	docker start $DOCKERNAME > /dev/null 2>&1
	docker ps | grep $DOCKERNAME
	if [ $? -eq 0 ]; then
        echo "容器启动成功"
	else
		echo "容器启动失败"
		exit -1
    fi
	start_time=$(date +%s)
	timoout=180
	echo "等待$MODELNAME模型加载...$timoout秒后超时,等待100秒"
	sleep 100
	while true; do
		rm -rf re
		code=$(curl -s -o re -w "%{http_code}" --location "http://127.0.0.1:$PORT/v1/chat/completions" --header 'Content-Type: application/json' --data $'{ "model": "'"$MODELNAME"'", "messages": [{  "role": "user", "content": "'"$QUESTION"'" }], "stream": false}')
		if [[ $code  == '200' ]] 
		then
			cat re | jq -e 'has("error")' > /dev/null && echo "$MODELNAME模型测试失败" && exit -1
			echo $MODELNAME:$(cat re  | jq .choices[].message.content)
			echo "$MODELNAME模型测试成功"
			break
		else
			current_time=$(date +%s)
			elapsed=$((current_time - start_time))
			if [[ $elapsed -ge $timoout ]]; then
				if [ -e re ]; then
					cat re
				fi	
				echo "$MODELNAME模型测试失败"
				exit -1
			fi
			remaining=$(($timoout - elapsed))
			if [ -e re ]; then
				cat re
			fi	
			echo "等待$MODELNAME模型加载...$remaining秒后超时"
			sleep $((10 < remaining ? 10 : remaining))
		fi
	done
done




exit $Pass