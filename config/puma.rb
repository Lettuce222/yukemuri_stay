# 本番ではスレッド数と DB 接続数の上限を揃えるため、database.yml と同じ環境変数を参照する。
threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

port ENV.fetch("PORT", 3000)

plugin :tmp_restart

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
