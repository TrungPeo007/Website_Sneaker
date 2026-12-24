<%@ page pageEncoding="UTF-8" %>
<style>
  .kpis{display:grid;grid-template-columns:repeat(auto-fit,minmax(170px,1fr));gap:14px;margin-bottom:24px}
  .kpi{border:1px solid #2c3238;border-top:3px solid #d4ff3f;border-radius:6px;padding:14px 18px;background:#181d21}
  .kpi span{display:block;color:#9aa4ad;font-size:14px}
  .kpi b{font-size:30px}
  .task{border:1px solid #2c3238;border-radius:8px;background:#181d21;padding:18px;margin-bottom:14px}
  .task header{display:flex;flex-wrap:wrap;justify-content:space-between;gap:8px;margin-bottom:10px}
  .task table{width:100%;margin-bottom:10px}
  .task input[type=number]{width:90px}
  .scroll{overflow-x:auto}
  .bar{width:140px;height:8px;accent-color:#d4ff3f}
</style>
