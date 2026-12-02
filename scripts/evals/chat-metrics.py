#!/usr/bin/env python3
"""Metricas de desempenho de um chat exportado do VS Code Copilot (chat.json).
Uso: python3 scripts/evals/chat-metrics.py <chat.json> [--budget-min N]
Mostra por interacao: tempo, espera humana, tokens, chamadas; e totais por ferramenta,
arquivos mais relidos, web_fetch/Google e leituras repetidas. Somente leitura.
"""
import json, sys, collections, re

def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    budget = None
    if '--budget-min' in sys.argv:
        budget = float(sys.argv[sys.argv.index('--budget-min') + 1])
    d = json.load(open(sys.argv[1], encoding='utf-8'))
    tot = collections.defaultdict(lambda: [0, 0.0]); files = collections.Counter()
    web = []; T_el = T_wait = T_out = T_calls = 0
    print(f"{'#':>2} {'tempo(s)':>9} {'espera(s)':>9} {'saida(tok)':>11} {'chamadas':>8}  mensagem")
    for i, r in enumerate(d['requests']):
        el = r.get('elapsedMs', 0) / 1000; wait = (r.get('timeSpentWaiting') or 0) / 1000
        out = r.get('completionTokens') or 0; calls = 0
        for x in r['response']:
            if x.get('kind') != 'toolInvocationSerialized' or not x.get('startedAt'): continue
            calls += 1; tid = x.get('toolId'); dur = ((x.get('completedAt') or x['startedAt']) - x['startedAt']) / 1000
            tot[tid][0] += 1; tot[tid][1] += dur
            m = x.get('invocationMessage'); m = m.get('value') if isinstance(m, dict) else str(m or '')
            if tid in ('view', 'rg', 'glob', 'apply_patch') and 'file:///' in m:
                files[re.sub(r'%3A', ':', m.split('file:///')[1].split(')')[0])[-80:]] += 1
            if tid == 'web_fetch':
                rd = x.get('resultDetails') or {}
                inp = rd.get('input', '') if isinstance(rd, dict) else ''
                web.append((round(dur), inp[:110].replace('\n', ' ')))
        msg = r.get('message', {}).get('text', '')[:50].replace('\n', ' ')
        print(f"{i:>2} {el:9.0f} {wait:9.0f} {out:11d} {calls:8d}  {msg}")
        T_el += el; T_wait += wait; T_out += out; T_calls += calls
    print(f"\nTOTAL: {T_el/60:.1f} min no relogio, {T_wait/60:.1f} min esperando a pessoa, {T_out} tokens de saida, {T_calls} chamadas")
    if budget is not None:
        agent = (T_el - T_wait) / 60
        print(f"Tempo do agente: {agent:.1f} min (orcamento {budget:.0f} min): {'DENTRO' if agent <= budget else 'ACIMA'}")
    print("\nFerramentas (chamadas, tempo total, media):")
    for k, v in sorted(tot.items(), key=lambda kv: -kv[1][1])[:10]:
        print(f"  {k:52s} {v[0]:4d} {v[1]:7.0f}s {v[1]/v[0]:5.1f}s")
    print("\nArquivos mais relidos/editados:")
    for f, c in files.most_common(8):
        flag = '  <-- repetido' if c >= 5 else ''
        print(f"  {c:3d}  {f}{flag}")
    if web:
        print(f"\nweb_fetch: {len(web)} chamadas")
        for s, u in web: print(f"  {s:4d}s {u}")
    return 0

if __name__ == '__main__':
    sys.exit(main())
