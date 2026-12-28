import pyodbc
from flask import Flask, jsonify, request
from flask_cors import CORS
app = Flask(__name__)
CORS(app)

# 数据库连接配置
db_config = 'DRIVER={SQL Server};SERVER=Cui\SQLEXPRESS;DATABASE=FlightFlow;Trusted_Connection=yes;'

@app.route('/api/flight-flow', methods=['GET'])
def get_flight_flow():
    # 获取参数
    time_point = request.args.get('time_point')

    # 连接数据库
    connection = pyodbc.connect(db_config)
    try:
        with connection.cursor() as cursor:
            # 编写SQL查询，查询指定时间点的流量
            sql = "SELECT FlightFlow FROM FlightInfo WHERE PredictTime = ?;"        
            cursor.execute(sql, (time_point,))
            result = cursor.fetchone()
            print(result)
            if result:
                flow_data = {'time_point': time_point, 'flow': result[0]}
            else:
                flow_data = {'time_point': time_point, 'flow': None}
            return jsonify(flow_data)
    finally:
        connection.close()

@app.route('/api/track', methods=['GET'])
def get_track():
    flight_id = request.args.get('id')
    flight_time = request.args.get('time')
    connection = pyodbc.connect(db_config)
    cursor = connection.cursor()
    try:
        query = "SELECT * FROM track WHERE id = ? AND PosTime = ?"
        cursor.execute(query, (flight_id, flight_time))
        rows = cursor.fetchall()
        # Convert rows to a list of dictionaries
        tracks = [dict(zip([column[0] for column in cursor.description], row)) for row in rows]
        return jsonify(tracks)
    except Exception as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        connection.close()
if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5000, debug=False)

